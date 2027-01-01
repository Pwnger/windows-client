//! Calls of Windows. The only place with `unsafe`: every call takes values of ours or a buffer that the system itself made.
#![allow(unsafe_code)]

use std::sync::LazyLock;
use std::sync::atomic::{AtomicI64, Ordering};
use std::time::Instant;

use msgr_gtk::finger::Finger;
use windows::Security::Credentials::UI::{
    UserConsentVerificationResult, UserConsentVerifier, UserConsentVerifierAvailability,
};
use windows::Win32::System::WinRT::IUserConsentVerifierInterop;
use windows::core::{HSTRING, factory};
use windows_future::IAsyncOperation;
use windows_sys::Win32::Foundation::{HWND, LPARAM};
use windows_sys::Win32::System::RemoteDesktop::{
    WTS_CURRENT_SERVER_HANDLE, WTS_CURRENT_SESSION, WTS_SESSIONSTATE_LOCK, WTSDisconnected,
    WTSFreeMemory, WTSINFOEXW, WTSQuerySessionInformationW, WTSSessionInfoEx,
};
use windows_sys::Win32::System::Threading::{CreateMutexW, GetCurrentThreadId};
use windows_sys::Win32::System::WindowsProgramming::QueryUnbiasedInterruptTime;
use windows_sys::Win32::UI::Input::KeyboardAndMouse::GetActiveWindow;
use windows_sys::Win32::UI::WindowsAndMessaging::{
    EnumThreadWindows, SetWindowDisplayAffinity, WDA_EXCLUDEFROMCAPTURE, WDA_MONITOR, WDA_NONE,
};
use windows_sys::core::{BOOL, w};

/// Whether the screen is locked now or the computer has slept since the last question.
pub fn locked() -> bool {
    slept() | screen()
}

/// `Instant` goes on in sleep and the other clock stands: when the first has run ahead, there was sleep.
fn slept() -> bool {
    static START: LazyLock<Instant> = LazyLock::new(Instant::now);
    static BEFORE: AtomicI64 = AtomicI64::new(i64::MAX);
    let mut awake = 0;
    // SAFETY: writes one number, in tenths of a microsecond, into ours.
    unsafe { QueryUnbiasedInterruptTime(&raw mut awake) };
    let all = START.elapsed().as_secs().cast_signed();
    let asleep = all - (awake / 10_000_000).cast_signed();
    // Whole seconds of two clocks may differ by one.
    asleep.saturating_sub(BEFORE.swap(asleep, Ordering::Relaxed)) > 1
}

/// Tells the installer and the uninstaller that the program runs: under it they would leave half of the files. It lasts as
/// long as the process.
pub fn mark_running() {
    // SAFETY: the name is a constant text that ends with a zero, and the system gives the mark up with the process.
    unsafe { CreateMutexW(std::ptr::null(), 0, w!("PwngerRuns")) };
}

/// No answer counts as "no": locking by time remains.
fn screen() -> bool {
    let (mut info, mut size) = (std::ptr::null_mut(), 0);
    // SAFETY: the system puts here its own buffer and its size, both live until the end of the call.
    let answered = unsafe {
        WTSQuerySessionInformationW(
            WTS_CURRENT_SERVER_HANDLE,
            WTS_CURRENT_SESSION,
            WTSSessionInfoEx,
            &raw mut info,
            &raw mut size,
        )
    };
    if answered == 0 || info.is_null() {
        return false;
    }
    let mut away = false;
    if size as usize >= size_of::<WTSINFOEXW>() {
        // SAFETY: the buffer is not shorter than the structure asked for, and its alignment is not relied on.
        let got = unsafe { info.cast::<WTSINFOEXW>().read_unaligned() };
        if got.Level == 1 {
            // SAFETY: at the first level the union holds exactly this.
            let about = unsafe { got.Data.WTSInfoExLevel1 };
            // Another person's turn at the computer, or a remote desktop that was closed, is no lock for the system.
            away = about.SessionFlags == WTS_SESSIONSTATE_LOCK.cast_signed()
                || about.SessionState == WTSDisconnected;
        }
    }
    // SAFETY: the buffer came from the call above and is not used any more.
    unsafe { WTSFreeMemory(info.cast()) };
    away
}

/// Keeps the windows of this thread out of screenshots, recordings and Recall, or lets them in again.
pub fn conceal(on: bool) {
    // SAFETY: the system calls `mark` with every window and with our number, and only until this call returns.
    unsafe { EnumThreadWindows(GetCurrentThreadId(), Some(mark), LPARAM::from(on)) };
}

unsafe extern "system" fn mark(window: HWND, on: LPARAM) -> BOOL {
    let modes: &[_] = if on == 0 {
        &[WDA_NONE]
    } else {
        // Before version 2004 of Windows 10 there is only a black rectangle in place of the window.
        &[WDA_EXCLUDEFROMCAPTURE, WDA_MONITOR]
    };
    // SAFETY: the window is ours and lives: this thread owns it and is busy here.
    let _ = modes.iter().any(|mode| unsafe { SetWindowDisplayAffinity(window, *mode) } != 0);
    // Go on to the next one.
    1
}

/// The question of the system. It leaves the screen when nobody waits for the answer any more.
struct Question(IAsyncOperation<UserConsentVerificationResult>);

impl Drop for Question {
    fn drop(&mut self) {
        // Allowed at any time, also after the answer.
        let _ = self.0.Cancel();
    }
}

/// Windows Hello: a finger, a face or the PIN of the computer. The question over a window came with Windows 11.
pub const HELLO: Finger = Finger {
    ready: || {
        Box::pin(async {
            hello().is_some()
                && match UserConsentVerifier::CheckAvailabilityAsync() {
                    Ok(asked) => asked.await == Ok(UserConsentVerifierAvailability::Available),
                    Err(_) => false,
                }
        })
    },
    ask: |why| {
        let asked = question(why);
        Box::pin(async move {
            let Some(asked) = asked else { return false };
            asked.0.clone().await == Ok(UserConsentVerificationResult::Verified)
        })
    },
    window: true,
};

fn hello() -> Option<IUserConsentVerifierInterop> {
    factory::<UserConsentVerifier, IUserConsentVerifierInterop>().ok()
}

fn question(why: &str) -> Option<Question> {
    // SAFETY: the window belongs to this thread, which is busy here, and the system copies the words.
    unsafe {
        let window = windows::Win32::Foundation::HWND(GetActiveWindow());
        hello()?.RequestVerificationForWindowAsync(window, &HSTRING::from(why)).ok().map(Question)
    }
}

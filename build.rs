//! The icon and the name of the program for Explorer and the task bar.
fn main() -> std::io::Result<()> {
    println!("cargo::rerun-if-changed=assets");
    if std::env::var_os("CARGO_CFG_WINDOWS").is_none() {
        return Ok(());
    }
    let mut about = winresource::WindowsResource::new();
    about.set_icon_with_id("assets/pwnger.ico", "1").set("ProductName", "Pwnger");
    about.set("FileDescription", "Pwnger").set("LegalCopyright", "AGPL-3.0-only");
    about.set("CompanyName", "PWN-ALL AUDITING, REVIEWING &TESTING CYBER RISKS CO. L.L.C");
    about.set_manifest_file("assets/pwnger.manifest").compile()
}

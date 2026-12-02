use std::fs;
use std::process::Command;

fn read_os_name() -> String {
    fs::read_to_string("/etc/os-release")
        .ok()
        .and_then(|data| data.lines()
            .find(|line| line.starts_with("PRETTY_NAME="))
            .map(|line| line.trim_start_matches("PRETTY_NAME=").trim_matches('"').to_string()))
        .unwrap_or_else(|| "Unknown Linux distribution".to_string())
}

fn main() {
    println!("OS-anything compatibility check");
    println!("Distribution: {}", read_os_name());

    match Command::new("uname").arg("-m").output() {
        Ok(output) => {
            let machine = String::from_utf8_lossy(&output.stdout).trim().to_string();
            println!("Machine architecture: {}", machine);
            if ["i686", "i586", "i486", "i386"].contains(&machine.as_str()) {
                println!("32-bit x86 architecture detected.");
            } else {
                println!("This machine is not reporting classic 32-bit x86.");
            }
        }
        Err(error) => eprintln!("Could not run uname: {}", error),
    }
    println!("Read-only report: no system settings were changed.");
}

use std::env;
use std::process;

/// Printed when no end is given. 15 is the smallest number that exercises
/// Fizz, Buzz, and FizzBuzz in one run.
const DEFAULT_MAX: u32 = 15;

fn main() {
    let args: Vec<String> = env::args().skip(1).collect();

    if args.iter().any(|a| a == "-h" || a == "--help") {
        print!("{}", help_text());
        return;
    }
    if args.iter().any(|a| a == "-V" || a == "--version") {
        println!("fizzbuzz {}", env!("CARGO_PKG_VERSION"));
        return;
    }

    let (start, end) = match args.len() {
        0 => (1, DEFAULT_MAX),
        1 => (1, parse_arg(&args[0])),
        2 => (parse_arg(&args[0]), parse_arg(&args[1])),
        n => usage_error(&format!("expected at most 2 numbers, got {n}")),
    };

    if start > end {
        usage_error(&format!("start {start} is greater than end {end}"));
    }

    for line in fizzbuzz::sequence(start, end) {
        println!("{line}");
    }
}

/// Parses one positional argument as a non-negative integer, or exits with a usage error.
fn parse_arg(raw: &str) -> u32 {
    match raw.parse::<u32>() {
        Ok(n) => n,
        Err(_) => usage_error(&format!("'{raw}' is not a non-negative integer")),
    }
}

/// Prints a usage error to stderr and exits with code 2.
fn usage_error(message: &str) -> ! {
    eprintln!("fizzbuzz: {message}");
    eprintln!("usage: fizzbuzz [START] [END]");
    process::exit(2);
}

fn help_text() -> String {
    let mut s = String::new();
    s.push_str(&format!(
        "fizzbuzz {} - print the FizzBuzz sequence for a range of numbers.\n\n",
        env!("CARGO_PKG_VERSION")
    ));
    s.push_str("usage:\n");
    s.push_str(&format!("  fizzbuzz              print 1..={DEFAULT_MAX}\n"));
    s.push_str("  fizzbuzz END          print 1..=END\n");
    s.push_str("  fizzbuzz START END    print START..=END\n");
    s.push_str("\noptions:\n");
    s.push_str("  -h, --help     print this help\n");
    s.push_str("  -V, --version  print version\n");
    s
}
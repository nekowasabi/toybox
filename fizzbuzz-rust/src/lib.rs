//! Core fizzbuzz logic, kept separate from argument handling so it can be
//! unit-tested and reused by the binary.

/// The label for a single number: "FizzBuzz", "Fizz", "Buzz", or the number itself.
pub fn render(n: u32) -> String {
    match (n % 3, n % 5) {
        (0, 0) => "FizzBuzz".to_string(),
        (0, _) => "Fizz".to_string(),
        (_, 0) => "Buzz".to_string(),
        _ => n.to_string(),
    }
}

/// The full sequence for the inclusive range `start..=end`, one entry per number.
pub fn sequence(start: u32, end: u32) -> impl Iterator<Item = String> {
    (start..=end).map(render)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn renders_plain_numbers() {
        assert_eq!(render(1), "1");
        assert_eq!(render(2), "2");
        assert_eq!(render(4), "4");
    }

    #[test]
    fn renders_fizz_buzz_fizzbuzz() {
        assert_eq!(render(3), "Fizz");
        assert_eq!(render(6), "Fizz");
        assert_eq!(render(9), "Fizz");
        assert_eq!(render(5), "Buzz");
        assert_eq!(render(10), "Buzz");
        assert_eq!(render(15), "FizzBuzz");
        assert_eq!(render(30), "FizzBuzz");
    }

    #[test]
    fn sequence_covers_range_inclusively() {
        let got: Vec<String> = sequence(1, 15).collect();
        assert_eq!(got.len(), 15);
        assert_eq!(got[0], "1");
        assert_eq!(got[14], "FizzBuzz");
    }

    #[test]
    fn sequence_handles_single_value() {
        assert_eq!(
            sequence(5, 5).collect::<Vec<_>>(),
            vec!["Buzz".to_string()]
        );
    }
}
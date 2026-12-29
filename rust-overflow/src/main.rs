const LIMIT: u8 = 80; // km/h

/// May the car go `extra` km/h faster?
fn may_speed_up(speed: u8, extra: u8) -> bool {
    speed + extra <= LIMIT
}

fn main() {
    let speed = 60;
    for extra in [10, 30, 200] {
        let answer = if may_speed_up(speed, extra) { "APPROVED" } else { "rejected" };
        println!("at {speed} km/h, add {extra:>3} -> {answer}");
    }
    println!("because 60 + 200 = {} for this computer", speed + 200);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_little_faster() { assert!(may_speed_up(60, 10)); }

    #[test]
    fn exactly_at_the_limit() { assert!(may_speed_up(60, 20)); }

    #[test]
    fn one_too_much() { assert!(!may_speed_up(60, 21)); }
}

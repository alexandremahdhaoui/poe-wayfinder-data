pub const POE1_STATS: &[u8] = include_bytes!("../data/poe1/stats.ndjson");
pub const POE1_ITEMS: &[u8] = include_bytes!("../data/poe1/items.ndjson");
pub const POE2_STATS: &[u8] = include_bytes!("../data/poe2/stats.ndjson");
pub const POE2_ITEMS: &[u8] = include_bytes!("../data/poe2/items.ndjson");
pub const POE2_AUGMENTS: &[u8] = include_bytes!("../data/poe2/augments.ndjson");

pub const POE1: &str = "poe1";
pub const POE2: &str = "poe2";

pub fn stats(game: &str) -> &'static [u8] {
    match game {
        POE1 => POE1_STATS,
        _ => POE2_STATS,
    }
}

pub fn items(game: &str) -> &'static [u8] {
    match game {
        POE1 => POE1_ITEMS,
        _ => POE2_ITEMS,
    }
}

pub fn augments(game: &str) -> &'static [u8] {
    match game {
        POE2 => POE2_AUGMENTS,
        _ => &[],
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn every_table() -> Vec<(&'static str, &'static [u8])> {
        vec![
            ("poe1 stats", POE1_STATS),
            ("poe1 items", POE1_ITEMS),
            ("poe2 stats", POE2_STATS),
            ("poe2 items", POE2_ITEMS),
            ("poe2 augments", POE2_AUGMENTS),
        ]
    }

    #[test]
    fn no_embedded_table_is_empty() {
        for (name, bytes) in every_table() {
            assert!(!bytes.is_empty(), "{name} is empty");
        }
    }

    #[test]
    fn every_embedded_table_starts_with_a_json_object() {
        for (name, bytes) in every_table() {
            assert_eq!(bytes[0], b'{', "{name} does not start a JSON object");
        }
    }

    #[test]
    fn every_embedded_table_ends_with_a_newline() {
        for (name, bytes) in every_table() {
            assert_eq!(bytes[bytes.len() - 1], b'\n', "{name} is truncated");
        }
    }

    #[test]
    fn the_two_games_carry_different_tables() {
        assert_ne!(stats(POE1), stats(POE2));
        assert_ne!(items(POE1), items(POE2));
    }

    #[test]
    fn an_unknown_game_reads_as_poe2() {
        assert_eq!(stats("poe3"), POE2_STATS);
        assert_eq!(items(""), POE2_ITEMS);
    }

    #[test]
    fn only_poe2_has_augments() {
        assert!(augments(POE1).is_empty());
        assert!(!augments(POE2).is_empty());
    }

    #[test]
    fn every_line_of_every_table_opens_an_object() {
        for (name, bytes) in every_table() {
            let text = std::str::from_utf8(bytes).unwrap_or_else(|e| panic!("{name}: {e}"));

            for (index, line) in text.lines().enumerate() {
                assert!(
                    line.starts_with('{') && line.ends_with('}'),
                    "{name} line {} is not one JSON object",
                    index + 1
                );
            }
        }
    }
}

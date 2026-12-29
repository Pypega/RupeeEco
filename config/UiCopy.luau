-- Generated from MyMods/content/RupeeEcoText.json. Do not edit directly.
local UiCopy = {
    intro = {
        description = "Rupee Economy is a gameplay affecting mod that alters the value and flow of rupees. Featuring multiple difficulty levels as a foundation that scale with progression.\n\nUnaware of the forces within {{Player_possessive_adjective}} own heart, {{Player_name}} has become the host to a conflict yet to unfold.",
        contact = "Discord: Pypega",
        version = "1.0.0",
        author = "Pypega",
        note = "While not implemented yet, the mod has a story that I am still refining.",
    },
    quest = {
        q_r_slingshot = {
            name = "Hungry {{Player_name}} (cat)",
            hint = "fishy fish to my dishy dish",
            description = "With a new bottle, partially filled with milk and some rupees {{Player_name}} is ready to take on an adventure.",
            reward = "30 rupees",
        },
    },
    story = {
        {
            chapter = 1,
            name = "A Quiet Village",
            entries = {
                {
                    id = "intro_cutscene_rusl",
                    entry = 1,
                    title = "The Cycle",
                    canon = true,
                    importance = "main",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x1010",
                        name = "M_001",
                        description = "Opening cutscene",
                    },
                    sections = {
                        {
                            details = "[[ht_gold]]As dusk settles[[/ht_gold]] over Ordon Village, Rusl speaks with {{Player_Name}} about the mysterious nature of twilight and the wider world beyond their peaceful home. Rusl wants to entrust {{Player_Name}} with a task that will take {{Player_object}} to Hyrule, giving {{Player_Name}} the opportunity to leave Ordon and see the kingdom beyond for the first time. However, before the journey can begin, Rusl must first consult with the Mayor about the matter.\n\n--- the day after ---\n[[ht_gold]]A hero rises[[/ht_gold]] from {{Player_possessive_adjective}} bed. Fado is calling {{Player_object}} and asking for help on the Ranch as he notices that {{Player_Horse}} is missing. ",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                        {
                            details = "[[ht_gold]]To find what is lost[[/ht_gold]] {{Player_Name}} is making {{Player_possessive_adjective}} way towards the gate making sure that {{Player_Horse}} didnt leave Ordon. Hearing a Horse and seeing the gate closed {{Player_Name}} is delighted to see {{Player_Horse}} accompanied by Ilia.\nShe not only cleaned {{Player_Horse}} but also reprimanded {{Player_Name}} to take better care of {{Player_Horse}}. In a hurry {{Player_Name}} is taking {{Player_Horse}} to reach Fado and his Ranch leaving Ilia behind. ",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                        {
                            details = "[[ht_gold]]While worries fill the air[[/ht_gold]] {{Player_Name}} is stopped by Sera who is voicing her concerns about the monkeys stealing from the village. She is also complaining about her Husband Hanch together with her Daughter Beth that he hasn't caught the monkeys yet. ",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                        {
                            details = "[[ht_gold]]There is no time to lose[[/ht_gold]] so {{Player_Name}} continues towards the ranch where {{Player_subject}} finds Fado and his goats. Ready to start herding the goats {{Player_Name}} together with {{Player_Horse}} carefully guide the goats towards the stable to not wake any raging emotions within them. Exhausted from the day {{Player_Name}} is leaving [[ht_gold]]as dusk settles again.[[/ht_gold]]",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                    },
                },
                {
                    id = "intro_talk_herding",
                    entry = 2,
                    title = "and herds till dusk falls again",
                    canon = true,
                    importance = "main",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x1011",
                        name = "M_001",
                        description = "Talked about herding until dusk",
                    },
                    sections = {
                        {
                            details = "[[ht_gold]]As dusk settles[[/ht_gold]]",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                    },
                },
                {
                    id = "testing_playerhorsecrash",
                    entry = 3,
                    title = "Testing Crash",
                    canon = false,
                    importance = "main",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x1012",
                        name = "M_001",
                        description = "Noticed that the player horse crashed",
                    },
                    sections = {
                        {
                            details = "notices that {{Player_Horse}} ",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                    },
                },
            },
        },
        {
            chapter = 2,
            name = "Chapter Two",
            entries = {
                {
                    id = "story_test_4",
                    entry = 1,
                    title = "Test: The Second Veil",
                    canon = true,
                    importance = "main",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x1a01",
                        name = "F_0221",
                        description = "Received Vessel of Light from the Kakariko spirit",
                    },
                    sections = {
                        {
                            details = "Placeholder Chapter 2 details for the second unlock test.",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                    },
                },
            },
        },
        {
            chapter = 3,
            name = "Chapter Three",
            entries = {
                {
                    id = "story_test_5",
                    entry = 1,
                    title = "Test: A Distant Gleam",
                    canon = false,
                    importance = "side",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x4b04",
                        name = "F_0615",
                        description = "Received Vessel of Light from Lanayru",
                    },
                    sections = {
                        {
                            details = "Placeholder Chapter 3 details for the third unlock test.",
                            unlock = {
                                kind = "override",
                                value = true,
                            },
                        },
                    },
                },
            },
        },
    },
    characters = {
        {
            id = "link",
            name = "Link",
            description = "A restless traveler whose name becomes clear only once the world recognizes him.",
            relevance = "This is the central figure behind the broader story arc and the first identity reveal in the campaign.",
            image = "",
            known = {
                kind = "override",
                value = true,
                name = "Link",
                description = "Player Character",
            },
            segments = {
                {
                    id = "link_veil",
                    title = "The First Veil",
                    details = "A quiet memory breaks through the horizon, revealing a route that was hidden until now.",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x1a01",
                        name = "F_0221",
                        description = "Link's first story segment unlocked",
                    },
                },
                {
                    id = "link_orbit",
                    title = "The Distant Orbit",
                    details = "The horizon bends once more, and the path ahead resolves into a long, unfinished journey.",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x4b04",
                        name = "F_0615",
                        description = "Link's second story segment unlocked",
                    },
                },
            },
        },
        {
            id = "rusl",
            name = "Rusl",
            segments = {
                {
                    id = "rusl_cutscene_intro",
                    title = "Introduction",
                    details = "\n\n\nA few days after {{Player_name}} and Rusl talked at the Ordon Spring ",
                    unlock = {
                        kind = "event_bit",
                        flag = "TBD",
                        name = "TBD - Wood Sword",
                        description = "TBD - Wood Sword",
                    },
                },
                {
                    id = "rusl_woodsword",
                    title = "Training with a Stick",
                    details = "",
                    unlock = {
                        kind = "event_bit",
                        flag = "",
                        name = "",
                        description = "",
                    },
                },
            },
            description = "Rusl is {{Player_name}}'s mentor in Ordon Village, tutoring {{Player_object}} in Sword fighting. He is the husband of Uli and father of Colin and a baby girl.",
            known = {
                kind = "override",
                value = true,
                name = "Ordonian",
                description = "Ordonian - Link Childhood",
            },
        },
        {
            id = "fado",
            name = "Fado",
            segments = {

            },
        },
        {
            id = "unknown_character_05",
            name = "Unknown Character 05",
            segments = {

            },
        },
        {
            id = "unknown_character_06",
            name = "Unknown Character 06",
            segments = {

            },
        },
        {
            id = "unknown_character_07",
            name = "Unknown Character 07",
            segments = {

            },
        },
        {
            id = "unknown_character_08",
            name = "Unknown Character 08",
            segments = {

            },
        },
        {
            id = "zelda",
            name = "Zelda",
            description = "A patient guardian whose memories and motives only become clear after trust is earned.",
            relevance = "Her story acts as a counterpoint to Link's, revealing the larger forces at work behind the conflict.",
            image = "experimental/zelda_placeholder",
            known = {
                kind = "event_bit",
                flag = "0x0d80",
                name = "F_0148",
                description = "Zelda identity revealed",
            },
            segments = {
                {
                    id = "zelda_veil",
                    title = "The Silent Watcher",
                    details = "A patient voice emerges from the past, carrying knowledge that the world has forgotten.",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x0804",
                        name = "F_0302",
                        description = "Zelda's first story segment unlocked",
                    },
                },
                {
                    id = "zelda_orbit",
                    title = "The Long Lantern",
                    details = "The final memory glows softly, redirecting the conflict toward a still-unfinished resolution.",
                    unlock = {
                        kind = "event_bit",
                        flag = "0x1210",
                        name = "F_0550",
                        description = "Zelda's second story segment unlocked",
                    },
                },
            },
        },
        {
            id = "unknown_character_09",
            name = "Unknown Character 09",
            segments = {

            },
        },
        {
            id = "unknown_character_10",
            name = "Unknown Character 10",
            segments = {

            },
        },
        {
            id = "unknown_character_11",
            name = "Unknown Character 11",
            segments = {

            },
        },
        {
            id = "unknown_character_12",
            name = "Unknown Character 12",
            segments = {

            },
        },
        {
            id = "unknown_character_13",
            name = "Unknown Character 13",
            segments = {

            },
        },
        {
            id = "unknown_character_14",
            name = "Unknown Character 14",
            segments = {

            },
        },
        {
            id = "unknown_character_15",
            name = "Unknown Character 15",
            segments = {

            },
        },
        {
            id = "unknown_character_16",
            name = "Unknown Character 16",
            segments = {

            },
        },
        {
            id = "unknown_character_17",
            name = "Unknown Character 17",
            segments = {

            },
        },
        {
            id = "unknown_character_18",
            name = "Unknown Character 18",
            segments = {

            },
        },
        {
            id = "unknown_character_19",
            name = "Unknown Character 19",
            segments = {

            },
        },
        {
            id = "unknown_character_20",
            name = "Unknown Character 20",
            segments = {

            },
        },
        {
            id = "unknown_character_21",
            name = "Unknown Character 21",
            segments = {

            },
        },
        {
            id = "unknown_character_22",
            name = "Unknown Character 22",
            segments = {

            },
        },
        {
            id = "unknown_character_23",
            name = "Unknown Character 23",
            segments = {

            },
        },
        {
            id = "unknown_character_24",
            name = "Unknown Character 24",
            segments = {

            },
        },
    },
}
return UiCopy

(() => {
  // MyMods/mods/RupeeEco/creact/theme.ts
  var C = {
    bg: "#060906",
    card: "#0b140e",
    panel: "#0d1a12",
    accent: "#3fa978",
    danger: "#c0554f",
    warning: "#80652f",
    text: "#eee8d4",
    dim: "#adb3b8",
    gold: "#c9a84c",
    border: "#826c36",
    buttonText: "#e7ddba",
    fontBody: "Raleway-Variable",
    fontSerif: "CinzelDecorative-Black",
    fontDisplay: "CinzelDecorative-Black",
    fontMono: "GeistMono-Regular",
    fontGame: "GameCube"
  };
  function layoutScale() {
    const layout = globalThis.__CR_MOD_UI__?.layout;
    if (!layout || layout.width <= 0 || layout.height <= 0) return 0.9;
    return Math.max(0.7, Math.min(4, Math.min(layout.width / 900, layout.height / 620) * 1.25)) * 0.9;
  }
  function compactLayout() {
    const width = globalThis.__CR_MOD_UI__?.layout.width;
    return typeof width === "number" && width > 0 && width / layoutScale() < 700;
  }
  var T = {
    micro: 14,
    metadata: 16,
    body: 18,
    heading: 20,
    lead: 24
  };
  var L = {
    viewPadding: 16,
    sectionGap: 6,
    actionGap: 6,
    rowGap: 8,
    rowPaddingY: 2,
    actionHeight: 36,
    secondaryActionHeight: 30,
    controlRadius: 3
  };

  // MyMods/mods/RupeeEco/creact/jsx.ts
  var scaledStyleProperties = /* @__PURE__ */ new Set([
    "width",
    "height",
    "minWidth",
    "minHeight",
    "maxWidth",
    "maxHeight",
    "top",
    "right",
    "bottom",
    "left",
    "gap",
    "rowGap",
    "columnGap",
    "padding",
    "paddingX",
    "paddingY",
    "paddingLeft",
    "paddingRight",
    "paddingTop",
    "paddingBottom",
    "margin",
    "marginX",
    "marginY",
    "marginLeft",
    "marginRight",
    "marginTop",
    "marginBottom",
    "borderWidth",
    "borderRadius",
    "fontSize",
    "letterSpacing"
  ]);
  function h(type, props, ...children) {
    const next = { ...props ?? {} };
    const key = next.key ?? null;
    delete next.key;
    if (typeof type === "string") {
      const style = { ...next.style ?? {} };
      if (type === "text" && style.fontSize == null) style.fontSize = T.body;
      const scale = layoutScale();
      for (const property of scaledStyleProperties) {
        if (typeof style[property] === "number") {
          style[property] = Math.round(style[property] * scale * 100) / 100;
        }
      }
      next.style = style;
    }
    const visibleChildren = children.filter((child) => child != null && child !== false);
    next.children = visibleChildren.length === 1 ? visibleChildren[0] : visibleChildren;
    return { $$typeof: /* @__PURE__ */ Symbol.for("react.transitional.element"), type, key, props: next };
  }

  // MyMods/mods/RupeeEco/creact/components/uiSound.tsx
  var soundUnavailable = false;
  function playUiSound(sound) {
    if (soundUnavailable) return;
    const native = globalThis.__cr_native;
    if (!native || typeof native.dispatch !== "function") {
      soundUnavailable = true;
      console.error("RupeeEco UI sounds unavailable: host bridge not found");
      return;
    }
    try {
      native.dispatch(JSON.stringify({ type: "audio/sound", sound }));
    } catch (error) {
      soundUnavailable = true;
      console.error("RupeeEco UI sound dispatch failed", error);
    }
  }
  function SoundBox({
    role,
    onClick,
    onPointerEnter,
    onPointerLeave,
    style,
    children
  }) {
    return /* @__PURE__ */ h(
      "box",
      {
        role,
        onPointerEnter: onClick ? () => {
          playUiSound("hover");
          onPointerEnter?.();
        } : onPointerEnter,
        onPointerLeave,
        onClick: onClick ? () => {
          playUiSound("click");
          onClick();
        } : void 0,
        style
      },
      children
    );
  }

  // MyMods/mods/RupeeEco/creact/components/mcontrol.tsx
  function Row({ label, value }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "row", justifyContent: "space-between", paddingY: L.rowPaddingY } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body } }, label), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontMono, fontSize: T.body } }, String(value)));
  }
  function Heading({ label, color = C.accent }) {
    return /* @__PURE__ */ h("text", { style: { color, paddingY: 2, fontFamily: C.fontDisplay, fontSize: T.heading } }, label);
  }
  function Group({ title, children }) {
    return /* @__PURE__ */ h(
      "box",
      {
        style: {
          flexDirection: "column",
          gap: L.sectionGap,
          paddingY: L.sectionGap
        }
      },
      children && /* @__PURE__ */ h(Heading, { label: title }),
      children
    );
  }
  function Button({
    label,
    active,
    onClick,
    color,
    secondary,
    textColor,
    compact,
    frameWidth
  }) {
    const React = globalThis.__CREACT_REACT__;
    const [hovered, setHovered] = React.useState(false);
    const handleHover = () => {
      setHovered(true);
      playUiSound("hover");
    };
    const handleClick = () => {
      playUiSound("click");
      onClick();
    };
    const scale = layoutScale();
    const width = globalThis.__CR_MOD_UI__.layout.width;
    const availableWidth = width - L.viewPadding * 4 * scale;
    const buttonWidth = frameWidth ?? 132;
    const danger = color === C.warning || color === C.danger;
    if ((!compact || frameWidth !== void 0) && (width <= 0 || buttonWidth * scale <= availableWidth)) {
      const FrameButton = globalThis.__CR_MOD_UI__.components.FrameButton;
      return /* @__PURE__ */ h("box", { onPointerLeave: () => setHovered(false), style: { position: "relative", alignSelf: "flex-start", flexShrink: 0 } }, /* @__PURE__ */ h(
        FrameButton,
        {
          width: buttonWidth * scale,
          height: (compact ? 32 : secondary ? 34 : 42) * scale,
          font: (compact ? T.metadata : T.body) * scale,
          label,
          selected: Boolean(active || hovered),
          danger,
          onHover: handleHover,
          onPress: handleClick
        }
      ));
    }
    return /* @__PURE__ */ h(
      SoundBox,
      {
        role: "button",
        onClick,
        style: {
          paddingY: 0,
          paddingX: compact ? 10 : secondary ? 10 : 12,
          backgroundColor: active ? color ?? C.accent : secondary ? "transparent" : C.card,
          borderColor: active ? C.gold : danger ? C.danger : secondary ? "transparent" : C.border,
          borderWidth: 1,
          borderRadius: L.controlRadius,
          fontFamily: C.fontSerif,
          height: compact ? 32 : secondary ? 34 : 42,
          alignSelf: "flex-start",
          alignItems: "center",
          justifyContent: "center"
        }
      },
      /* @__PURE__ */ h(
        "text",
        {
          style: {
            color: textColor ?? (active ? C.bg : danger ? C.danger : secondary ? C.dim : C.buttonText),
            fontFamily: C.fontBody,
            fontSize: compact ? T.metadata : T.body,
            fontWeight: 700,
            whiteSpace: "nowrap"
          }
        },
        label
      )
    );
  }

  // MyMods/mods/RupeeEco/creact/uiCopy.ts
  var UiCopy = {
    "intro": {
      "description": "Rupee Economy is a gameplay affecting mod that alters the value and flow of rupees. Featuring multiple difficulty levels as a foundation that scale with progression.\n\nUnaware of the forces within {{Player_possessive_adjective}} own heart, {{Player_name}} has become the host to a conflict yet to unfold.",
      "contact": "Discord: Pypega",
      "version": "1.0.0",
      "author": "Pypega",
      "note": "While not implemented yet, the mod has a story that I am still refining."
    },
    "quest": {
      "q_r_slingshot": {
        "name": "Hungry {{Player_name}} (cat)",
        "hint": "fishy fish to my dishy dish",
        "description": "With a new bottle, partially filled with milk and some rupees {{Player_name}} is ready to take on an adventure.",
        "reward": "30 rupees"
      }
    },
    "story": [
      {
        "chapter": 1,
        "name": "A Quiet Village",
        "entries": [
          {
            "id": "intro_cutscene_rusl",
            "entry": 1,
            "title": "The Cycle",
            "canon": true,
            "importance": "main",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x1010",
              "name": "M_001",
              "description": "Opening cutscene"
            },
            "sections": [
              {
                "details": "[[ht_gold]]As dusk settles[[/ht_gold]] over Ordon Village, Rusl speaks with {{Player_Name}} about the mysterious nature of twilight and the wider world beyond their peaceful home. Rusl wants to entrust {{Player_Name}} with a task that will take {{Player_object}} to Hyrule, giving {{Player_Name}} the opportunity to leave Ordon and see the kingdom beyond for the first time. However, before the journey can begin, Rusl must first consult with the Mayor about the matter.\n\n--- the day after ---\n[[ht_gold]]A hero rises[[/ht_gold]] from {{Player_possessive_adjective}} bed. Fado is calling {{Player_object}} and asking for help on the Ranch as he notices that {{Player_Horse}} is missing. ",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              },
              {
                "details": "[[ht_gold]]To find what is lost[[/ht_gold]] {{Player_Name}} is making {{Player_possessive_adjective}} way towards the gate making sure that {{Player_Horse}} didnt leave Ordon. Hearing a Horse and seeing the gate closed {{Player_Name}} is delighted to see {{Player_Horse}} accompanied by Ilia.\nShe not only cleaned {{Player_Horse}} but also reprimanded {{Player_Name}} to take better care of {{Player_Horse}}. In a hurry {{Player_Name}} is taking {{Player_Horse}} to reach Fado and his Ranch leaving Ilia behind. ",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              },
              {
                "details": "[[ht_gold]]While worries fill the air[[/ht_gold]] {{Player_Name}} is stopped by Sera who is voicing her concerns about the monkeys stealing from the village. She is also complaining about her Husband Hanch together with her Daughter Beth that he hasn't caught the monkeys yet. ",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              },
              {
                "details": "[[ht_gold]]There is no time to lose[[/ht_gold]] so {{Player_Name}} continues towards the ranch where {{Player_subject}} finds Fado and his goats. Ready to start herding the goats {{Player_Name}} together with {{Player_Horse}} carefully guide the goats towards the stable to not wake any raging emotions within them. Exhausted from the day {{Player_Name}} is leaving [[ht_gold]]as dusk settles again.[[/ht_gold]]",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              }
            ]
          },
          {
            "id": "intro_talk_herding",
            "entry": 2,
            "title": "and herds till dusk falls again",
            "canon": true,
            "importance": "main",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x1011",
              "name": "M_001",
              "description": "Talked about herding until dusk"
            },
            "sections": [
              {
                "details": "[[ht_gold]]As dusk settles[[/ht_gold]]",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              }
            ]
          },
          {
            "id": "testing_playerhorsecrash",
            "entry": 3,
            "title": "Testing Crash",
            "canon": false,
            "importance": "main",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x1012",
              "name": "M_001",
              "description": "Noticed that the player horse crashed"
            },
            "sections": [
              {
                "details": "notices that {{Player_Horse}} ",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              }
            ]
          }
        ]
      },
      {
        "chapter": 2,
        "name": "Chapter Two",
        "entries": [
          {
            "id": "story_test_4",
            "entry": 1,
            "title": "Test: The Second Veil",
            "canon": true,
            "importance": "main",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x1a01",
              "name": "F_0221",
              "description": "Received Vessel of Light from the Kakariko spirit"
            },
            "sections": [
              {
                "details": "Placeholder Chapter 2 details for the second unlock test.",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              }
            ]
          }
        ]
      },
      {
        "chapter": 3,
        "name": "Chapter Three",
        "entries": [
          {
            "id": "story_test_5",
            "entry": 1,
            "title": "Test: A Distant Gleam",
            "canon": false,
            "importance": "side",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x4b04",
              "name": "F_0615",
              "description": "Received Vessel of Light from Lanayru"
            },
            "sections": [
              {
                "details": "Placeholder Chapter 3 details for the third unlock test.",
                "unlock": {
                  "kind": "override",
                  "value": true
                }
              }
            ]
          }
        ]
      }
    ],
    "characters": [
      {
        "id": "link",
        "name": "Link",
        "description": "A restless traveler whose name becomes clear only once the world recognizes him.",
        "relevance": "This is the central figure behind the broader story arc and the first identity reveal in the campaign.",
        "image": "",
        "known": {
          "kind": "override",
          "value": true,
          "name": "Link",
          "description": "Player Character"
        },
        "segments": [
          {
            "id": "link_veil",
            "title": "The First Veil",
            "details": "A quiet memory breaks through the horizon, revealing a route that was hidden until now.",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x1a01",
              "name": "F_0221",
              "description": "Link's first story segment unlocked"
            }
          },
          {
            "id": "link_orbit",
            "title": "The Distant Orbit",
            "details": "The horizon bends once more, and the path ahead resolves into a long, unfinished journey.",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x4b04",
              "name": "F_0615",
              "description": "Link's second story segment unlocked"
            }
          }
        ]
      },
      {
        "id": "rusl",
        "name": "Rusl",
        "segments": [
          {
            "id": "rusl_cutscene_intro",
            "title": "Introduction",
            "details": "\n\n\nA few days after {{Player_name}} and Rusl talked at the Ordon Spring ",
            "unlock": {
              "kind": "event_bit",
              "flag": "TBD",
              "name": "TBD - Wood Sword",
              "description": "TBD - Wood Sword"
            }
          },
          {
            "id": "rusl_woodsword",
            "title": "Training with a Stick",
            "details": "",
            "unlock": {
              "kind": "event_bit",
              "flag": "",
              "name": "",
              "description": ""
            }
          }
        ],
        "description": "Rusl is {{Player_name}}'s mentor in Ordon Village, tutoring {{Player_object}} in Sword fighting. He is the husband of Uli and father of Colin and a baby girl.",
        "known": {
          "kind": "override",
          "value": true,
          "name": "Ordonian",
          "description": "Ordonian - Link Childhood"
        }
      },
      {
        "id": "fado",
        "name": "Fado",
        "segments": []
      },
      {
        "id": "unknown_character_05",
        "name": "Unknown Character 05",
        "segments": []
      },
      {
        "id": "unknown_character_06",
        "name": "Unknown Character 06",
        "segments": []
      },
      {
        "id": "unknown_character_07",
        "name": "Unknown Character 07",
        "segments": []
      },
      {
        "id": "unknown_character_08",
        "name": "Unknown Character 08",
        "segments": []
      },
      {
        "id": "zelda",
        "name": "Zelda",
        "description": "A patient guardian whose memories and motives only become clear after trust is earned.",
        "relevance": "Her story acts as a counterpoint to Link's, revealing the larger forces at work behind the conflict.",
        "image": "experimental/zelda_placeholder",
        "known": {
          "kind": "event_bit",
          "flag": "0x0d80",
          "name": "F_0148",
          "description": "Zelda identity revealed"
        },
        "segments": [
          {
            "id": "zelda_veil",
            "title": "The Silent Watcher",
            "details": "A patient voice emerges from the past, carrying knowledge that the world has forgotten.",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x0804",
              "name": "F_0302",
              "description": "Zelda's first story segment unlocked"
            }
          },
          {
            "id": "zelda_orbit",
            "title": "The Long Lantern",
            "details": "The final memory glows softly, redirecting the conflict toward a still-unfinished resolution.",
            "unlock": {
              "kind": "event_bit",
              "flag": "0x1210",
              "name": "F_0550",
              "description": "Zelda's second story segment unlocked"
            }
          }
        ]
      },
      {
        "id": "unknown_character_09",
        "name": "Unknown Character 09",
        "segments": []
      },
      {
        "id": "unknown_character_10",
        "name": "Unknown Character 10",
        "segments": []
      },
      {
        "id": "unknown_character_11",
        "name": "Unknown Character 11",
        "segments": []
      },
      {
        "id": "unknown_character_12",
        "name": "Unknown Character 12",
        "segments": []
      },
      {
        "id": "unknown_character_13",
        "name": "Unknown Character 13",
        "segments": []
      },
      {
        "id": "unknown_character_14",
        "name": "Unknown Character 14",
        "segments": []
      },
      {
        "id": "unknown_character_15",
        "name": "Unknown Character 15",
        "segments": []
      },
      {
        "id": "unknown_character_16",
        "name": "Unknown Character 16",
        "segments": []
      },
      {
        "id": "unknown_character_17",
        "name": "Unknown Character 17",
        "segments": []
      },
      {
        "id": "unknown_character_18",
        "name": "Unknown Character 18",
        "segments": []
      },
      {
        "id": "unknown_character_19",
        "name": "Unknown Character 19",
        "segments": []
      },
      {
        "id": "unknown_character_20",
        "name": "Unknown Character 20",
        "segments": []
      },
      {
        "id": "unknown_character_21",
        "name": "Unknown Character 21",
        "segments": []
      },
      {
        "id": "unknown_character_22",
        "name": "Unknown Character 22",
        "segments": []
      },
      {
        "id": "unknown_character_23",
        "name": "Unknown Character 23",
        "segments": []
      },
      {
        "id": "unknown_character_24",
        "name": "Unknown Character 24",
        "segments": []
      }
    ]
  };

  // MyMods/mods/RupeeEco/creact/views/mv_Intro.tsx
  function mv_Intro({
    intro
  }) {
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: L.viewPadding } }, /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontBody, fontSize: T.heading, paddingY: 10 } }, intro.description ?? UiCopy.intro.description), /* @__PURE__ */ h(Heading, { label: "About this mod", color: C.accent }), /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 28, paddingTop: 8 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontSize: T.body } }, "Created by ", intro.author ?? UiCopy.intro.author)), /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontSize: T.body } }, "Version ", intro.version ?? UiCopy.intro.version), /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontSize: T.body } }, intro.contact ?? UiCopy.intro.contact)));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Quests.tsx
  function mv_Quests({ quests }) {
    const React = globalThis.__CREACT_REACT__;
    const [filter, setFilter] = React.useState("all");
    const visibleQuests = quests.filter(
      (quest) => filter === "all" || (filter === "completed" ? quest.completed : !quest.completed)
    );
    return /* @__PURE__ */ h(
      "box",
      {
        style: {
          flexDirection: "column",
          gap: 10,
          backgroundColor: "transparent",
          padding: 16
        }
      },
      /* @__PURE__ */ h(
        "box",
        {
          style: {
            flexDirection: "row",
            alignItems: "center",
            flexWrap: "wrap",
            gap: L.actionGap,
            paddingBottom: 6
          }
        },
        /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontSerif, fontSize: T.body } }, "Show"),
        /* @__PURE__ */ h(Button, { compact: true, frameWidth: 80, label: "All", active: filter === "all", onClick: () => setFilter("all") }),
        /* @__PURE__ */ h(
          Button,
          {
            compact: true,
            frameWidth: 132,
            label: "Completed",
            active: filter === "completed",
            onClick: () => setFilter("completed")
          }
        ),
        /* @__PURE__ */ h(
          Button,
          {
            compact: true,
            frameWidth: 132,
            label: "Incomplete",
            active: filter === "incomplete",
            onClick: () => setFilter("incomplete")
          }
        )
      ),
      visibleQuests.map((quest) => /* @__PURE__ */ h("box", { key: quest.id }, /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: L.sectionGap } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", gap: L.rowGap } }, /* @__PURE__ */ h("text", { style: { color: C.gold, fontFamily: C.fontDisplay, fontSize: T.lead } }, quest.completed ? quest.name : "???"), /* @__PURE__ */ h(
        "text",
        {
          style: {
            color: quest.completed ? C.accent : C.dim,
            fontFamily: C.fontSerif,
            fontSize: T.body
          }
        },
        quest.completed ? "Completed" : "Incomplete"
      )), quest.completed ? /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 5 } }, /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontBody, fontSize: T.body } }, quest.description), /* @__PURE__ */ h("box", { style: { flexDirection: "row", gap: L.rowGap, paddingY: L.rowPaddingY } }, /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.body } }, "Reward"), /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontSize: T.body } }, quest.reward))) : /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 5 } }, /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontSerif, fontSize: T.body } }, "Hint"), /* @__PURE__ */ h("text", { style: { color: C.gold, fontFamily: C.fontBody, fontSize: T.body } }, quest.hint))))),
      visibleQuests.length === 0 && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.body } }, "No quests match this filter.")
    );
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Stats.tsx
  function signed(value = 0) {
    return value > 0 ? `+${value}` : String(value);
  }
  function CompareRow({ label, current, lifetime, header = false }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", width: "100%", paddingY: 3 } }, /* @__PURE__ */ h("text", { style: { width: "42%", color: C.buttonText, fontFamily: C.fontBody, fontSize: T.metadata, fontWeight: header ? 700 : 400 } }, label), /* @__PURE__ */ h("text", { style: { width: "29%", color: C.accent, fontFamily: header ? C.fontBody : C.fontMono, fontSize: T.metadata, textAlign: "right" } }, current), /* @__PURE__ */ h("text", { style: { width: "29%", color: C.gold, fontFamily: header ? C.fontBody : C.fontMono, fontSize: T.metadata, textAlign: "right" } }, lifetime));
  }
  function CompareHeader() {
    return /* @__PURE__ */ h(CompareRow, { label: "Metric", current: "Current save", lifetime: "Lifetime", header: true });
  }
  function ActivityRows({ stats, global }) {
    const counters = [
      ["hits", "Attack hits"],
      ["enemyDamages", "Enemy damage events"],
      ["kills", "Enemy kills"],
      ["parries", "Parries"],
      ["blocks", "Shield blocks"],
      ["shieldAttacks", "Shield attacks"],
      ["itemUses", "Item uses"],
      ["rolls", "Front rolls"],
      ["rollCrashes", "Roll crashes"],
      ["swims", "Swimming starts"],
      ["climbs", "Climbs / wall catches"],
      ["horseRides", "Horse rides"],
      ["deathsByZeroRupees", "Zero-rupee death events"]
    ];
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: "100%" } }, /* @__PURE__ */ h(CompareHeader, null), counters.map(([key, label]) => /* @__PURE__ */ h(CompareRow, { key, label, current: stats[key] ?? 0, lifetime: global[key] ?? 0 })));
  }
  function TwilightRows({ current = {}, lifetime = {} }) {
    const effects = [
      { amount: "gainSuppressed", count: "gainSuppressedCount", label: "Shadow: gains suppressed", direction: -1 },
      { amount: "lossPrevented", count: "lossPreventedCount", label: "Light: losses prevented", direction: 1 },
      { amount: "invertedToLoss", count: "invertedToLossCount", label: "Gain turned into loss", direction: -1 },
      { amount: "invertedToGain", count: "invertedToGainCount", label: "Loss turned into gain", direction: 1 }
    ];
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: "100%" } }, effects.map(({ amount, count, label, direction }) => /* @__PURE__ */ h(
      CompareRow,
      {
        key: amount,
        label,
        current: `${signed((current[amount] ?? 0) * direction)} (${current[count] ?? 0}x)`,
        lifetime: `${signed((lifetime[amount] ?? 0) * direction)} (${lifetime[count] ?? 0}x)`
      }
    )));
  }
  function TableRow({ cells, widths, header = false }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: "100%" } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", width: "100%", alignItems: "center", paddingY: 4 } }, cells.map((cell, index) => /* @__PURE__ */ h("text", { key: index, style: {
      width: `${widths[index]}%`,
      color: header ? C.gold : index === 0 ? C.buttonText : C.text,
      fontFamily: header || index === 0 ? C.fontBody : C.fontMono,
      fontSize: T.micro,
      fontWeight: header ? 700 : 400,
      textAlign: index === 0 ? "left" : "right"
    } }, cell))), /* @__PURE__ */ h("box", { style: { height: 1, width: "100%", backgroundColor: C.border } }));
  }
  function twilightValue(stats, amount, count, direction) {
    return `${signed((stats?.[amount] ?? 0) * direction)} / ${stats?.[count] ?? 0}`;
  }
  function SourceTables({ groups }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: "100%" } }, groups.filter((group) => (group.details?.length ?? 0) > 0).map((group) => /* @__PURE__ */ h(Group, { key: group.id, title: group.label }, /* @__PURE__ */ h(TableRow, { header: true, widths: [32, 8, 14, 14, 14, 18], cells: ["Action", "Count", "Gained", "Lost", "Twilight", "Final + / -"] }), (group.details ?? []).map((detail) => /* @__PURE__ */ h(TableRow, { key: detail.id, widths: [32, 8, 14, 14, 14, 18], cells: [
      detail.label,
      detail.actions ?? 0,
      signed(detail.gained),
      signed(-(detail.lost ?? 0)),
      signed(detail.reversed),
      `${signed(detail.finalGained)} / ${signed(-(detail.finalLost ?? 0))}`
    ] })), /* @__PURE__ */ h("text", { style: { color: C.gold, fontFamily: C.fontBody, fontSize: T.metadata, marginTop: 8 } }, "Twilight effects: amount / triggers"), /* @__PURE__ */ h(TableRow, { header: true, widths: [32, 17, 17, 17, 17], cells: ["Action", "Shadow", "Light", "Gain to loss", "Loss to gain"] }), (group.details ?? []).map((detail) => /* @__PURE__ */ h(TableRow, { key: detail.id, widths: [32, 17, 17, 17, 17], cells: [
      detail.label,
      twilightValue(detail.twilight, "gainSuppressed", "gainSuppressedCount", -1),
      twilightValue(detail.twilight, "lossPrevented", "lossPreventedCount", 1),
      twilightValue(detail.twilight, "invertedToLoss", "invertedToLossCount", -1),
      twilightValue(detail.twilight, "invertedToGain", "invertedToGainCount", 1)
    ] })))));
  }
  function mv_Stats({
    stats,
    global,
    sourceBreakdown,
    emit
  }) {
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: 16, width: "100%" } }, /* @__PURE__ */ h(Group, { title: "All actions: totals" }, /* @__PURE__ */ h(CompareHeader, null), /* @__PURE__ */ h(CompareRow, { label: "Final rupees gained", current: signed(stats.rupeesGained), lifetime: signed(global.rupeesGained) }), /* @__PURE__ */ h(CompareRow, { label: "Final rupees lost", current: signed(-(stats.rupeesLost ?? 0)), lifetime: signed(-(global.rupeesLost ?? 0)) }), /* @__PURE__ */ h(CompareRow, { label: "Net rupees", current: signed((stats.rupeesGained ?? 0) - (stats.rupeesLost ?? 0)), lifetime: signed((global.rupeesGained ?? 0) - (global.rupeesLost ?? 0)) }), /* @__PURE__ */ h(CompareRow, { label: "Rupee actions", current: stats.rupeeActions ?? 0, lifetime: global.rupeeActions ?? 0 })), /* @__PURE__ */ h(Group, { title: "All actions: Twilight" }, /* @__PURE__ */ h(CompareHeader, null), /* @__PURE__ */ h(CompareRow, { label: "Twilight adjustment", current: signed(sourceBreakdown.reduce((sum, group) => sum + (group.reversed ?? 0), 0)), lifetime: signed((global.sourceBreakdown ?? []).reduce((sum, group) => sum + (group.reversed ?? 0), 0)) }), /* @__PURE__ */ h(TwilightRows, { current: stats.twilight, lifetime: global.twilight })), /* @__PURE__ */ h(Group, { title: "Current save: actions" }, /* @__PURE__ */ h(SourceTables, { groups: sourceBreakdown })), /* @__PURE__ */ h(Group, { title: "Lifetime: actions" }, /* @__PURE__ */ h(SourceTables, { groups: global.sourceBreakdown ?? [] })), /* @__PURE__ */ h(Group, { title: "Activity" }, /* @__PURE__ */ h(ActivityRows, { stats, global })), /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 8, paddingTop: 4 } }, /* @__PURE__ */ h(
      Button,
      {
        label: "Reset current save stats",
        frameWidth: 250,
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("resetStats")
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: "Reset global stats",
        frameWidth: 200,
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("resetGlobalStats")
      }
    )));
  }

  // MyMods/mods/RupeeEco/creact/components/mvisual_Rupee.tsx
  var RUPEE_PIXEL_GRID = [
    "WWWWBBBWWWW",
    "WWWBBGBBWWW",
    "WWBBGGGWBWW",
    "WBGGGGGGWBW",
    "BGBBBBGGGGB",
    "BGGBBGGGGWB",
    "BGGBBGGGGWB",
    "BGGBBGGGGWB",
    "BGGBBGGGGWB",
    "BGGBBGGGGWB",
    "BGBBBBGGWWB",
    "WBGGGGGGWBW",
    "WWBBGGGBBWW",
    "WWWBBGBBWWW",
    "WWWWBBBWWWW"
  ];
  function RupeePixelGlyph({
    tint,
    shineColumn = -1,
    hovered = false,
    selected = false
  }) {
    const colors = { B: "#000000", G: tint, W: "#ffffff" };
    const isWhiteFacet = (rowIndex, row, cellIndex) => row[cellIndex] === "W" && [
      row[cellIndex - 1],
      row[cellIndex + 1],
      RUPEE_PIXEL_GRID[rowIndex - 1]?.[cellIndex],
      RUPEE_PIXEL_GRID[rowIndex + 1]?.[cellIndex]
    ].includes("G");
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "center", gap: 0 } }, RUPEE_PIXEL_GRID.map((row, rowIndex) => /* @__PURE__ */ h("box", { key: rowIndex, style: { flexDirection: "row", gap: 0 } }, row.split("").map((cell, cellIndex) => /* @__PURE__ */ h(
      "box",
      {
        key: cellIndex,
        style: {
          width: 2,
          height: 2,
          backgroundColor: cell === "G" && shineColumn === cellIndex ? "#ffffff" : isWhiteFacet(rowIndex, row, cellIndex) && (hovered || selected) ? tint : cell === "W" ? isWhiteFacet(rowIndex, row, cellIndex) ? "#ffffff" : "transparent" : colors[cell] || "transparent"
        }
      }
    )))));
  }
  function BagSilhouette() {
    const bagGrid = [
      ".....BBBBB.....",
      "....BCCCCCB....",
      "...BCCCCCCCB...",
      "..BCCCCCCCCCB..",
      ".BCCCCCCCCCCCB.",
      "BCCCCCCCCCCCCCB",
      "BCCCCCCCCCCCCCB",
      "BCCCCCCCCCCCCCB",
      "BCCCCCCCCCCCCCB",
      "BCCCCCCCCCCCCCB",
      ".BCCCCCCCCCCCB.",
      "..BCCCCCCCCCB..",
      "...BBBBBBBBB..."
    ];
    return /* @__PURE__ */ h(
      "box",
      {
        style: {
          position: "absolute",
          top: 14,
          flexDirection: "column",
          alignItems: "center",
          gap: 0,
          zIndex: 0
        }
      },
      bagGrid.map((row, rowIndex) => /* @__PURE__ */ h("box", { key: rowIndex, style: { flexDirection: "row", gap: 0 } }, row.split("").map((cell, cellIndex) => /* @__PURE__ */ h(
        "box",
        {
          key: cellIndex,
          style: {
            width: 3,
            height: 3,
            backgroundColor: cell === "B" ? "#1a0f09" : cell === "C" ? "#9a6038" : "transparent"
          }
        }
      ))))
    );
  }
  function DifficultyButton({
    label,
    active,
    onClick,
    icon,
    tint
  }) {
    const React = globalThis.__CREACT_REACT__;
    const [hovered, setHovered] = React.useState(false);
    const [shineColumn, setShineColumn] = React.useState(-1);
    React.useEffect(() => {
      if (!hovered || active) {
        setShineColumn(-1);
        return void 0;
      }
      const timer = setInterval(() => setShineColumn((column) => (column + 1) % 11), 90);
      return () => clearInterval(timer);
    }, [hovered, active]);
    return /* @__PURE__ */ h(
      SoundBox,
      {
        role: "button",
        onClick,
        onPointerEnter: () => setHovered(true),
        onPointerLeave: () => setHovered(false),
        style: {
          width: 58,
          height: 70,
          position: "relative",
          alignItems: "center",
          justifyContent: "center",
          backgroundColor: "transparent",
          borderRadius: 0
        }
      },
      active && /* @__PURE__ */ h(BagSilhouette, null),
      icon ? /* @__PURE__ */ h(
        "image",
        {
          asset: icon,
          style: {
            width: 30,
            height: 40,
            transform: active ? "matrix(0.9903, -0.1392, 0.1392, 0.9903, 0, 0)" : "matrix(1, 0, 0, 1, 0, 0)"
          }
        }
      ) : /* @__PURE__ */ h(
        "box",
        {
          style: {
            position: "relative",
            zIndex: 1,
            flexDirection: "column",
            alignItems: "center",
            gap: 1,
            transform: active ? "matrix(0.9903, -0.1392, 0.1392, 0.9903, 0, 0)" : "matrix(1, 0, 0, 1, 0, 0)"
          }
        },
        /* @__PURE__ */ h(
          RupeePixelGlyph,
          {
            tint,
            shineColumn,
            hovered: hovered && !active,
            selected: active
          }
        )
      )
    );
  }

  // MyMods/mods/RupeeEco/creact/components/mtable_Progression.tsx
  function mtable_Progression({ categories }) {
    if (compactLayout()) {
      return /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 8 } }, categories.map((item) => /* @__PURE__ */ h("box", { key: item.category, style: { flexDirection: "column", gap: 2 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body } }, item.category, " (", item.units, ")"), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontMono, fontSize: T.metadata } }, "Gain/unit ", (item.gainByUnit ?? 0).toFixed(2), " | Total ", (item.totalGain ?? 1).toFixed(2)), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontMono, fontSize: T.metadata } }, "Loss/unit ", (item.lossByUnit ?? 0).toFixed(2), " | Total ", (item.totalLoss ?? 1).toFixed(2)))));
    }
    const widths = ["30%", "10%", "15%", "15%", "15%", "15%"];
    const cell = (value, index, color = C.text, header = false) => /* @__PURE__ */ h(
      "text",
      {
        style: {
          color,
          width: widths[index],
          textAlign: index === 0 ? "left" : "center",
          fontFamily: header || index === 0 ? C.fontBody : C.fontMono,
          fontSize: header ? T.metadata : T.body,
          fontWeight: header ? 600 : 400
        }
      },
      String(value)
    );
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4, width: "100%", maxWidth: 1100 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row" } }, /* @__PURE__ */ h("box", { style: { width: "40%" } }), /* @__PURE__ */ h("text", { style: { width: "30%", textAlign: "center", color: C.buttonText, fontFamily: C.fontBody, fontSize: T.metadata, fontWeight: 600 } }, "Per unit"), /* @__PURE__ */ h("text", { style: { width: "30%", textAlign: "center", color: C.buttonText, fontFamily: C.fontBody, fontSize: T.metadata, fontWeight: 600 } }, "Total")), /* @__PURE__ */ h("box", { style: { flexDirection: "row" } }, cell("Category", 0, C.buttonText, true), cell("Units", 1, C.buttonText, true), cell("Gain", 2, C.buttonText, true), cell("Loss", 3, C.buttonText, true), cell("Gain", 4, C.buttonText, true), cell("Loss", 5, C.buttonText, true)), categories.map((item) => /* @__PURE__ */ h("box", { key: item.category, style: { flexDirection: "row" } }, cell(item.category, 0), cell(item.units, 1, C.dim), cell((item.gainByUnit ?? 0).toFixed(2), 2), cell((item.lossByUnit ?? 0).toFixed(2), 3), cell((item.totalGain ?? 1).toFixed(2), 4), cell((item.totalLoss ?? 1).toFixed(2), 5))));
  }

  // MyMods/mods/RupeeEco/creact/shared/settingsDifficulty.ts
  var DIFFICULTY_ORDER = ["green", "blue", "yellow", "red", "purple", "orange", "silver"];
  var DIFFICULTY_TINTS = {
    green: "#55c85a",
    blue: "#6f9cff",
    yellow: "#f4df50",
    red: "#ef6666",
    purple: "#bc73f3",
    orange: "#f2a04e",
    silver: "#d8dde5"
  };
  var difficultyLabel = (value) => value ? value[0].toUpperCase() + value.slice(1) : value;

  // MyMods/mods/RupeeEco/creact/views/mv_Settings_Breakdown.tsx
  function BreakdownRow({ label, value }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", paddingY: 3, width: 220 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body, flexGrow: 1 } }, label), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontMono, fontSize: T.body, width: 48, textAlign: "right" } }, String(value)));
  }
  function ScalingSummary({ scaling }) {
    const items = [
      { label: "Total gain", value: (scaling.finalGain ?? 1).toFixed(2) },
      { label: "Total loss", value: (scaling.finalLoss ?? 1).toFixed(2) },
      { label: "Composition", value: "Additive / uncapped" }
    ];
    return /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 24, paddingY: 4 } }, items.map((item) => /* @__PURE__ */ h("box", { key: item.label, style: { flexDirection: "column", gap: 2, flexGrow: 1 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body } }, item.label), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontMono, fontSize: T.body } }, item.value))));
  }
  function mv_Settings_Breakdown({ difficulty, difficultyIcons, scaling, settings, categories, emit }) {
    const controlRows = [
      { label: "Broke death", value: settings.deathAtZeroRupees ? "On" : "Off" },
      { label: "New events", value: settings.newEventsLive ? "On" : "Off" },
      { label: "Rupee sound", value: settings.playRupeeSound ?? true ? "On" : "Off" }
    ];
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column" } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", gap: 24 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: 220, minHeight: 104 } }, /* @__PURE__ */ h(Heading, { label: "Active difficulty", color: C.accent }), /* @__PURE__ */ h(
      DifficultyButton,
      {
        label: difficultyLabel(difficulty),
        tint: DIFFICULTY_TINTS[difficulty] ?? "#d6b46a",
        active: true,
        icon: difficultyIcons[difficulty],
        onClick: () => emit("setSettingsTab", { value: "difficulty" })
      }
    )), /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: 300, minHeight: 104 } }, /* @__PURE__ */ h(Heading, { label: "Configured controls", color: C.accent }), controlRows.map((entry) => /* @__PURE__ */ h(BreakdownRow, { key: entry.label, label: entry.label, value: entry.value })))), /* @__PURE__ */ h(Group, { title: "Active Scaling" }, /* @__PURE__ */ h(ScalingSummary, { scaling }), /* @__PURE__ */ h(mtable_Progression, { categories })));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Settings_Difficulty.tsx
  var metricGroups = [
    { title: "Damage and combat", metrics: [
      { label: "Loss per damage unit", key: "damageRupeeLossPerDamage", format: "rupees" },
      { label: "Death at zero rupees", key: "deathAtZeroRupees", format: "boolean" },
      { label: "Hit reward per roll", key: "hitRewardAmount", format: "rupees" },
      { label: "Hit status 0 chance", key: "hitStatus0Chance", format: "chance" },
      { label: "Hit status 1 chance", key: "hitStatus1Chance", format: "chance" },
      { label: "Hit status 2 chance", key: "hitStatus2Chance", format: "chance" },
      { label: "Hit status 2 rolls", key: "hitStatus2Rolls" },
      { label: "Enemy kill chance", key: "enemyKillRewardChance", format: "chance" },
      { label: "Enemy kill reward", key: "enemyKillRewardAmount", format: "rupees" },
      { label: "Parry window", key: "parryWindowMs", format: "ms" },
      { label: "Parry reward chance", key: "parryRewardChance", format: "chance" },
      { label: "Parry reward", key: "parryRewardAmount", format: "rupees" },
      { label: "Shield block chance", key: "shieldBlockRewardChance", format: "chance" },
      { label: "Shield block reward", key: "shieldBlockRewardAmount", format: "rupees" }
    ] },
    { title: "Item use", metrics: [
      { label: "Combat item cost chance", key: "itemUseCostChance", format: "chance" },
      { label: "Item base cost", key: "itemUseCostAmount", format: "rupees" },
      { label: "Non-combat costs", key: "nonCombatCosts", format: "boolean" },
      { label: "New events active", key: "newEventsLive", format: "boolean" }
    ] },
    { title: "Roll and movement", metrics: [
      { label: "Roll event odds", key: "rollEventOdds", format: "odds" },
      { label: "Roll gain", key: "rollGainAmount", format: "rupees" },
      { label: "Roll loss", key: "rollLoseAmount", format: "rupees" },
      { label: "Roll crash loss chance", key: "rollCrashLossChance", format: "chance" },
      { label: "Roll crash loss", key: "rollCrashLossAmount", format: "rupees" },
      { label: "Movement event odds", key: "movementEventOdds", format: "odds" },
      { label: "Movement gain", key: "movementGainAmount", format: "rupees" },
      { label: "Movement loss", key: "movementLoseAmount", format: "rupees" }
    ] },
    { title: "Progression scaling", metrics: [
      { label: "Heart baseline", key: "heartScalingBaselineContainers" },
      { label: "Gain / extra heart", key: "heartGainScalingPerContainer", format: "scale" },
      { label: "Loss / extra heart", key: "heartLossScalingPerContainer", format: "scale" },
      { label: "Gain / dungeon clear", key: "progressionDungeonGainPerClear", format: "scale" },
      { label: "Loss / dungeon clear", key: "progressionDungeonLossPerClear", format: "scale" },
      { label: "Gain / key item", key: "progressionKeyItemGainPerItem", format: "scale" },
      { label: "Loss / key item", key: "progressionKeyItemLossPerItem", format: "scale" },
      { label: "Enemy base factor", key: "enemyScalingMultiplier", format: "factor" },
      { label: "Player base factor", key: "playerScalingMultiplier", format: "factor" }
    ] },
    { title: "Critical hearts", metrics: [
      { label: "Minimum missing hearts", key: "criticalMissingHearts" },
      { label: "Maximum remaining hearts", key: "criticalRemaining" },
      { label: "Loss coefficient", key: "criticalDamageMultiplier", format: "factor" },
      { label: "Gain coefficient", key: "criticalRewardMultiplier", format: "factor" }
    ] },
    { title: "Twilight effects", metrics: [
      { label: "Shadow chance", key: "twilightShadowLeakChance", format: "chance" },
      { label: "Shadow gain reduction", key: "twilightShadowLeakAmount", format: "rupees" },
      { label: "Light chance", key: "twilightLightSuppressionChance", format: "chance" },
      { label: "Light loss reduction", key: "twilightLightSuppressionAmount", format: "rupees" },
      { label: "Random inversion chance", key: "twilightInversionChance", format: "chance" },
      { label: "Random inversion amount", key: "twilightInversionAmount", format: "rupees" }
    ] }
  ];
  function metricValue(metric, data, tier) {
    const value = metric.key === "criticalRemaining" ? data.criticalHeartThresholds?.[tier] ?? 2 : metric.key === "nonCombatCosts" ? !["green", "blue"].includes(tier) && Boolean(data.newEventsLive) : data[metric.key];
    if (value === void 0 || value === null) return "-";
    if (metric.format === "boolean") return value ? "On" : "Off";
    if (typeof value !== "number") return String(value);
    if (metric.format === "chance") return `${value}%`;
    if (metric.format === "odds") return `1/${value}`;
    if (metric.format === "rupees") return `${value} R`;
    if (metric.format === "ms") return `${value} ms`;
    if (metric.format === "scale") return `${Number((value * 100).toFixed(2))}%`;
    if (metric.format === "factor") return `${value}x`;
    return String(value);
  }
  var COMPACT_GLYPH_SCALE = 0.82;
  var COMPACT_BAG_TOP = -13;
  function CompactDifficultyButton({ name, active, onClick }) {
    return /* @__PURE__ */ h(SoundBox, { role: "button", onClick, style: { width: 38, height: 50, position: "relative", alignItems: "center", justifyContent: "center" } }, /* @__PURE__ */ h("box", { style: { position: "absolute", width: 45, height: 45, alignItems: "center", justifyContent: "center" } }, /* @__PURE__ */ h("box", { style: { position: "absolute", top: COMPACT_BAG_TOP, left: 0, right: 0, height: 45 } }, active && /* @__PURE__ */ h(BagSilhouette, null)), /* @__PURE__ */ h("box", { style: { position: "relative", zIndex: 1, transform: `matrix(${COMPACT_GLYPH_SCALE}, 0, 0, ${COMPACT_GLYPH_SCALE}, 0, 0)` } }, /* @__PURE__ */ h(RupeePixelGlyph, { tint: DIFFICULTY_TINTS[name] ?? "#d6b46a", selected: active }))));
  }
  function CompareRow2({ label, a, b }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", paddingY: 3 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: 14, flexGrow: 1 } }, label), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", width: 160, flexShrink: 0 } }, /* @__PURE__ */ h("text", { style: { color: C.accent, fontFamily: C.fontMono, fontSize: 14, width: 72, textAlign: "right" } }, String(a)), /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontMono, fontSize: 14, width: 16, textAlign: "center" } }, "|"), /* @__PURE__ */ h("text", { style: { color: C.gold, fontFamily: C.fontMono, fontSize: 14, width: 72, textAlign: "left" } }, String(b))));
  }
  function MetricColumns({ children }) {
    const midpoint = Math.ceil(children.length / 2);
    return /* @__PURE__ */ h("box", { style: { flexDirection: compactLayout() ? "column" : "row", gap: 16, width: "100%", maxWidth: 1e3 } }, /* @__PURE__ */ h("box", { style: { flexGrow: 1, flexBasis: 0 } }, children.slice(0, midpoint)), /* @__PURE__ */ h("box", { style: { flexGrow: 1, flexBasis: 0 } }, children.slice(midpoint)));
  }
  function mv_Settings_Difficulty({ difficulty, difficultyIcons, difficultyData, settings, emit }) {
    const React = globalThis.__CREACT_REACT__;
    const [compareMode, setCompareMode] = React.useState(false);
    const [compareLeft, setCompareLeft] = React.useState(difficulty);
    const [compareRight, setCompareRight] = React.useState(
      () => difficultyData ? DIFFICULTY_ORDER.find((key) => key !== difficulty && difficultyData[key]) ?? difficulty : difficulty
    );
    const tierKeys = DIFFICULTY_ORDER.filter((key) => Boolean(difficultyData?.[key]));
    const compareLeftData = difficultyData?.[compareLeft] ?? {};
    const compareRightData = difficultyData?.[compareRight] ?? {};
    const selectDifficulty = (name) => emit("setDifficulty", { value: name });
    const difficultyButton = (name) => /* @__PURE__ */ h(
      DifficultyButton,
      {
        label: difficultyLabel(name),
        tint: DIFFICULTY_TINTS[name],
        active: difficulty === name,
        icon: difficultyIcons[name],
        onClick: () => selectDifficulty(name)
      }
    );
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column" } }, /* @__PURE__ */ h(Group, { title: "Selection" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 10 } }, !compareMode && /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6, alignItems: "center" } }, tierKeys.map((key) => difficultyButton(key))), /* @__PURE__ */ h("box", { style: { flexDirection: "column", justifyContent: "center" } }, /* @__PURE__ */ h(
      Button,
      {
        label: `Compare: ${compareMode ? "ON" : "OFF"}`,
        active: compareMode,
        compact: true,
        onClick: () => {
          if (!compareMode) {
            setCompareLeft(difficulty);
            setCompareRight(tierKeys.find((key) => key !== difficulty) ?? difficulty);
          }
          setCompareMode((value) => !value);
        }
      }
    )))), compareMode && /* @__PURE__ */ h(Group, { title: "Compare difficulty presets" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", gap: 8, marginBottom: 4 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4, flexGrow: 1, minWidth: 0 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: 14 } }, "Left"), /* @__PURE__ */ h("box", { style: { flexDirection: "row", gap: 1, alignItems: "center", flexWrap: "wrap" } }, tierKeys.map((key) => /* @__PURE__ */ h(CompactDifficultyButton, { key, name: key, active: compareLeft === key, onClick: () => setCompareLeft(key) })))), /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4, flexGrow: 1, minWidth: 0 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: 14 } }, "Right"), /* @__PURE__ */ h("box", { style: { flexDirection: "row", gap: 1, alignItems: "center", flexWrap: "wrap" } }, tierKeys.map((key) => /* @__PURE__ */ h(CompactDifficultyButton, { key, name: key, active: compareRight === key, onClick: () => setCompareRight(key) }))))), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", paddingY: 4 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: 14, flexGrow: 1 } }, "Metric"), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", width: 160 } }, /* @__PURE__ */ h("text", { style: { color: C.accent, fontSize: 14, width: 72, textAlign: "right" } }, difficultyLabel(compareLeft)), /* @__PURE__ */ h("box", { style: { width: 16 } }), /* @__PURE__ */ h("text", { style: { color: C.gold, fontSize: 14, width: 72 } }, difficultyLabel(compareRight))))), metricGroups.map((group) => /* @__PURE__ */ h(Group, { key: group.title, title: group.title }, /* @__PURE__ */ h(MetricColumns, null, group.metrics.map((metric) => compareMode ? /* @__PURE__ */ h(CompareRow2, { key: metric.key, label: metric.label, a: metricValue(metric, compareLeftData, compareLeft), b: metricValue(metric, compareRightData, compareRight) }) : /* @__PURE__ */ h(Row, { key: metric.key, label: metric.label, value: metricValue(metric, settings, difficulty) }))))));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Settings_Controls.tsx
  function mv_Settings_Controls({ difficulty, settings, emit }) {
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column" } }, /* @__PURE__ */ h(Group, { title: "Controls" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6, paddingTop: 4 } }, difficulty === "silver" ? /* @__PURE__ */ h("box", { style: { height: 42, paddingX: 12, justifyContent: "center", borderWidth: 1, borderColor: C.border, backgroundColor: C.card } }, /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata } }, "Broke death: ON (locked on Silver)")) : /* @__PURE__ */ h(
      Button,
      {
        label: `Broke death: ${settings.deathAtZeroRupees ? "ON" : "OFF"}`,
        frameWidth: 195,
        active: Boolean(settings.deathAtZeroRupees),
        onClick: () => emit("setSetting", {
          key: "deathAtZeroRupees",
          value: !settings.deathAtZeroRupees
        })
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: `New events: ${settings.newEventsLive ? "ON" : "OFF"}`,
        frameWidth: 195,
        active: Boolean(settings.newEventsLive),
        onClick: () => emit("setSetting", {
          key: "newEventsLive",
          value: !settings.newEventsLive
        })
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: `Rupee sound: ${settings.playRupeeSound ?? true ? "ON" : "OFF"}`,
        frameWidth: 205,
        active: Boolean(settings.playRupeeSound ?? true),
        onClick: () => emit("setSetting", {
          key: "playRupeeSound",
          value: !(settings.playRupeeSound ?? true)
        })
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: `Dev Tools: ${settings.devTools === true ? "ON" : "OFF"}`,
        frameWidth: 195,
        active: settings.devTools === true,
        onClick: () => emit("setSetting", { key: "devTools", value: settings.devTools !== true })
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: `Diagnostic log: ${settings.diagnosticLogging === true ? "ON" : "OFF"}`,
        frameWidth: 220,
        active: settings.diagnosticLogging === true,
        onClick: () => emit("setSetting", { key: "diagnosticLogging", value: settings.diagnosticLogging !== true })
      }
    )), /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata } }, "Diagnostic log includes nearby actor snapshots. The game log remains active.")));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Settings_Pronouns.tsx
  var modes = ["male", "female", "neutral", "custom"];
  var labels = {
    subject: "Subject",
    object: "Object",
    possessive_adjective: "Possessive adjective",
    possessive_pronoun: "Possessive pronoun",
    reflexive: "Reflexive"
  };
  var fields = ["subject", "object", "possessive_adjective", "possessive_pronoun", "reflexive"];
  var maxBytes = 32;
  function byteLength(value) {
    return Array.from(value).reduce((length, character) => {
      const code = character.codePointAt(0) ?? 0;
      return length + (code <= 127 ? 1 : code <= 2047 ? 2 : code <= 65535 ? 3 : 4);
    }, 0);
  }
  function valueFor(identity, customValues, mode, field) {
    if (mode === "custom") return customValues[field] ?? "-";
    return identity.presets?.[mode]?.[field] ?? "-";
  }
  function mv_Settings_Pronouns({ identity, saveKey, emit }) {
    const React = globalThis.__CREACT_REACT__;
    const [mode, setMode] = React.useState(identity.mode ?? "male");
    const [customValues, setCustomValues] = React.useState(identity.custom ?? {});
    const [selectedField, setSelectedField] = React.useState(fields[0]);
    const [error, setError] = React.useState("");
    const [focused, setFocused] = React.useState(false);
    const inputRef = React.useRef(null);
    const capturing = React.useRef(false);
    const compact = compactLayout();
    const custom = identity.custom;
    React.useEffect(() => setMode(identity.mode ?? "male"), [identity.mode, identity.active, saveKey]);
    React.useEffect(() => {
      setCustomValues(custom ?? {});
      setError("");
    }, [identity.active, saveKey, custom?.subject, custom?.object, custom?.possessive_adjective, custom?.possessive_pronoun, custom?.reflexive]);
    React.useEffect(() => setFocused(false), [identity.active, saveKey, mode]);
    React.useEffect(() => () => {
      if (capturing.current) {
        capturing.current = false;
        emit("capturePronounText", { active: false });
        globalThis.__cr_native?.setFocus(0);
      }
    }, [identity.active, saveKey, mode]);
    const selectMode = (option) => {
      setMode(option);
      setError("");
      if (identity.active && option !== "custom") {
        emit("savePronouns", { mode: option, custom: customValues });
      }
    };
    const append = (character) => {
      const next = (customValues[selectedField] ?? "") + character;
      if (byteLength(next) > maxBytes) {
        setError("Each value must be at most 32 UTF-8 bytes.");
        return;
      }
      setCustomValues({ ...customValues, [selectedField]: next });
      setError("");
    };
    const erase = () => {
      setCustomValues({ ...customValues, [selectedField]: Array.from(customValues[selectedField] ?? "").slice(0, -1).join("") });
      setError("");
    };
    const focusInput = () => {
      if (!globalThis.__cr_native || typeof globalThis.__cr_native.setFocus !== "function" || inputRef.current === null) {
        setError("Text input is unavailable.");
        return;
      }
      globalThis.__cr_native.setFocus(inputRef.current);
    };
    const save = () => {
      if (!identity.active) return;
      if (fields.some((field) => !(customValues[field] ?? "").trim() || byteLength(customValues[field] ?? "") > maxBytes || /[\x00-\x1f\x7f]/.test(customValues[field] ?? ""))) {
        setError("Enter all five values; each must be at most 32 UTF-8 bytes.");
        return;
      }
      emit("savePronouns", { mode, custom: customValues });
      setError("");
    };
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column" } }, /* @__PURE__ */ h(Group, { title: "Pronoun preference" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6 } }, modes.map((option) => /* @__PURE__ */ h(
      Button,
      {
        key: option,
        label: option[0].toUpperCase() + option.slice(1),
        active: mode === option,
        onClick: () => selectMode(option)
      }
    ))), (!identity.active || mode === "custom") && /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata } }, !identity.active ? "Open an active save to store pronouns." : "Select a form and type, then save all five values. Use the Backspace button to delete.")), /* @__PURE__ */ h("box", { style: { width: "100%", maxWidth: 720 } }, /* @__PURE__ */ h(Group, { title: "Comparison" }, !compact && /* @__PURE__ */ h("box", { style: { flexDirection: "row", paddingY: 3 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body, flexGrow: 1 } }, "Form"), modes.map((option) => /* @__PURE__ */ h("text", { key: option, style: { color: option === mode ? C.accent : C.dim, fontFamily: C.fontMono, fontSize: T.metadata, width: 92, textAlign: "center" } }, option[0].toUpperCase() + option.slice(1)))), fields.map((field) => /* @__PURE__ */ h("box", { key: field, style: { flexDirection: compact ? "column" : "row", paddingY: 3 } }, /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontBody, fontSize: T.body, flexGrow: 1 } }, labels[field]), /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", width: compact ? "100%" : void 0 } }, modes.map((option) => /* @__PURE__ */ h("text", { key: option, style: { color: option === mode ? C.text : C.dim, fontFamily: C.fontMono, fontSize: T.metadata, width: compact ? "25%" : 92, textAlign: "center" } }, compact ? `${option[0].toUpperCase()}: ` : "", valueFor(identity, customValues, option, field)))))))), mode === "custom" && identity.active && /* @__PURE__ */ h(Group, { title: "Edit custom pronouns" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6 } }, fields.map((field) => /* @__PURE__ */ h(Button, { key: field, compact: true, label: labels[field], active: selectedField === field, onClick: () => setSelectedField(field) }))), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontMono, fontSize: T.body } }, labels[selectedField], ": ", customValues[selectedField] ?? "", " (", byteLength(customValues[selectedField] ?? ""), "/", maxBytes, " bytes)"), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", flexWrap: "wrap", gap: 6 } }, /* @__PURE__ */ h(
      "box",
      {
        onClick: focusInput,
        style: {
          width: 280,
          minWidth: 160,
          maxWidth: 420,
          flexGrow: 1,
          flexShrink: 1,
          height: 38,
          paddingX: 8,
          borderWidth: 1,
          borderColor: focused ? C.accent : C.border,
          backgroundColor: C.card
        }
      },
      /* @__PURE__ */ h(
        "textinput",
        {
          ref: inputRef,
          value: customValues[selectedField] ?? "",
          caretPos: (customValues[selectedField] ?? "").length,
          focused,
          placeholder: "Click here to type",
          style: { width: "100%", height: "100%", color: C.text, fontFamily: C.fontMono, fontSize: T.body },
          onFocus: () => {
            setFocused(true);
            if (!capturing.current) {
              capturing.current = true;
              emit("capturePronounText", { active: true });
            }
          },
          onBlur: () => {
            setFocused(false);
            if (capturing.current) {
              capturing.current = false;
              emit("capturePronounText", { active: false });
            }
          },
          onTextInput: (event) => append(event.text),
          onKeyDown: (event) => {
            if (event.key === "Backspace") erase();
            else if (event.key === "Return" || event.key === "Enter" || event.key === "KeypadEnter" || event.key === "Escape") {
              globalThis.__cr_native?.setFocus(0);
            }
          }
        }
      )
    ), /* @__PURE__ */ h(Button, { compact: true, label: "Backspace", onClick: erase }), /* @__PURE__ */ h(Button, { compact: true, label: "Clear", onClick: () => {
      setCustomValues({ ...customValues, [selectedField]: "" });
      setError("");
    } })), error !== "" && /* @__PURE__ */ h("text", { style: { color: C.danger, fontFamily: C.fontBody, fontSize: T.metadata } }, error), /* @__PURE__ */ h(Button, { label: "Save custom pronouns", frameWidth: 240, onClick: save })));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Settings.tsx
  function mv_Settings({
    difficulty,
    difficultyIcons,
    difficultyData,
    settingsTab = "breakdown",
    scaling,
    settings,
    identity,
    saveKey,
    categories,
    emit
  }) {
    const subviews = ["breakdown", "difficulty", "controls", "pronouns"];
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: 16 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6, paddingBottom: 6 } }, subviews.map((tab) => /* @__PURE__ */ h(
      Button,
      {
        key: tab,
        label: tab[0].toUpperCase() + tab.slice(1),
        active: settingsTab === tab,
        onClick: () => emit("setSettingsTab", { value: tab })
      }
    ))), settingsTab === "breakdown" && /* @__PURE__ */ h(
      mv_Settings_Breakdown,
      {
        difficulty,
        difficultyIcons,
        scaling,
        settings,
        categories,
        emit
      }
    ), settingsTab === "difficulty" && /* @__PURE__ */ h(
      mv_Settings_Difficulty,
      {
        difficulty,
        difficultyIcons,
        difficultyData,
        settings,
        emit
      }
    ), settingsTab === "controls" && /* @__PURE__ */ h(mv_Settings_Controls, { difficulty, settings, emit }), settingsTab === "pronouns" && /* @__PURE__ */ h(mv_Settings_Pronouns, { identity, saveKey, emit }));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Import.tsx
  function mv_Import({
    profiles,
    emit
  }) {
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: 16 } }, /* @__PURE__ */ h(Heading, { label: "Import settings", color: C.gold }), /* @__PURE__ */ h("text", { style: { color: C.dim } }, "Statistics remain separate."), profiles.map((item) => /* @__PURE__ */ h("box", { key: item, style: { flexDirection: "row", alignItems: "center", flexWrap: "wrap", gap: 8, paddingTop: 6, width: "100%" } }, /* @__PURE__ */ h(Button, { label: "Import", frameWidth: 104, onClick: () => emit("importSettings", { saveNo: item }) }), /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontBody, flexGrow: 1, flexShrink: 1, minWidth: 0 } }, item))));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Debug.tsx
  function mv_Debug({ emit }) {
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: 16 } }, /* @__PURE__ */ h(Group, { title: "Rupees" }, /* @__PURE__ */ h(Button, { label: "+50", onClick: () => emit("debugRupees", { amount: 50 }) }), /* @__PURE__ */ h(
      Button,
      {
        label: "-50",
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("debugRupees", { amount: -50 })
      }
    )), /* @__PURE__ */ h(Group, { title: "Health" }, /* @__PURE__ */ h(Button, { label: "3 hearts", onClick: () => emit("debugHearts", { hearts: 3 }) }), /* @__PURE__ */ h(Button, { label: "5 hearts", onClick: () => emit("debugHearts", { hearts: 5 }) }), /* @__PURE__ */ h(Button, { label: "7 hearts", onClick: () => emit("debugHearts", { hearts: 7 }) }), /* @__PURE__ */ h(
      Button,
      {
        label: "1 damage",
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("debugDamage", { amount: 1 })
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: "4 damage",
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("debugDamage", { amount: 4 })
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: "12 damage",
        color: C.danger,
        onClick: () => emit("debugDamage", { amount: 12 })
      }
    )), /* @__PURE__ */ h(Group, { title: "Heart container test" }, /* @__PURE__ */ h("text", { style: { color: C.danger, fontFamily: C.fontBody } }, "Use a backup save in an open area. Pickup marks this stage's heart as collected."), /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody } }, "It may not appear if this stage's heart was already collected."), /* @__PURE__ */ h(
      Button,
      {
        label: "Spawn heart container",
        frameWidth: 220,
        color: C.warning,
        onClick: () => emit("debugSpawnHeartContainer")
      }
    )));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Discovery.tsx
  function mv_Discovery({
    discovery,
    emit
  }) {
    const probes = discovery.probes ?? {};
    const before = discovery.before ?? {};
    const after = discovery.after ?? {};
    const changes = discovery.eventBits?.changes ?? [];
    const timeline = discovery.timeline ?? [];
    const React = globalThis.__CREACT_REACT__;
    const [page, setPage] = React.useState("probes");
    const [expandedChangeOffset, setExpandedChangeOffset] = React.useState(null);
    const [expandedTimelineIndex, setExpandedTimelineIndex] = React.useState(null);
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: 16 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", gap: 6, paddingBottom: 8 } }, /* @__PURE__ */ h(Button, { label: "Probes", active: page === "probes", onClick: () => setPage("probes") }), /* @__PURE__ */ h(Button, { label: "Records", active: page === "records", onClick: () => setPage("records") }), /* @__PURE__ */ h(Button, { label: "Items", active: page === "items", onClick: () => setPage("items") })), page === "items" ? /* @__PURE__ */ h(React.Fragment, null, /* @__PURE__ */ h(Group, { title: "Item pickup discovery" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6, paddingTop: 4 } }, /* @__PURE__ */ h(
      Button,
      {
        label: `Coordinates: ${discovery.itemCoordinates ? "ON" : "OFF"}`,
        frameWidth: 200,
        active: discovery.itemCoordinates,
        onClick: () => emit(
          "setItemDiscoveryOption",
          { key: "itemDiscoveryCoordinates", value: !discovery.itemCoordinates }
        )
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: `Auto export: ${discovery.itemAutoExport ? "ON" : "OFF"}`,
        frameWidth: 200,
        active: discovery.itemAutoExport,
        onClick: () => emit(
          "setItemDiscoveryOption",
          { key: "itemDiscoveryAutoExport", value: !discovery.itemAutoExport }
        )
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: `Vanilla run: ${discovery.itemStatus?.vanillaCapture ? "ON" : "OFF"}`,
        frameWidth: 200,
        active: discovery.itemStatus?.vanillaCapture,
        onClick: () => emit(
          "setVanillaCapture",
          { value: !discovery.itemStatus?.vanillaCapture }
        )
      }
    ), /* @__PURE__ */ h(Button, { label: "Export JSON", frameWidth: 150, onClick: () => emit("exportItemDiscovery") }), /* @__PURE__ */ h(
      Button,
      {
        label: "Clear item records",
        frameWidth: 200,
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("clearItemDiscovery")
      }
    ), /* @__PURE__ */ h(Button, { label: "Refresh", secondary: true, onClick: () => emit("refresh") })), /* @__PURE__ */ h(Row, { label: "Session ID", value: discovery.itemStatus?.sessionId ?? "No active save" }), discovery.itemMessage && /* @__PURE__ */ h("text", { style: { color: C.warning } }, discovery.itemMessage), discovery.itemBaselineMessage && /* @__PURE__ */ h("text", { style: { color: C.warning } }, discovery.itemBaselineMessage), discovery.itemExportMessage && /* @__PURE__ */ h("text", { style: { color: C.warning } }, discovery.itemExportMessage), discovery.itemStatus?.vanillaMessage && /* @__PURE__ */ h("text", { style: { color: C.warning } }, discovery.itemStatus.vanillaMessage), ["chest", "pickup", "presented", "dialogue"].map((source) => /* @__PURE__ */ h(
      Row,
      {
        key: source,
        label: `${source} detection`,
        value: discovery.itemStatus?.capabilities?.[source] ? "Registered" : "Unavailable"
      }
    )), (discovery.itemStatus?.hooks ?? []).filter((hook) => !hook.available).map((hook) => /* @__PURE__ */ h("text", { key: hook.name, style: { color: C.warning } }, "Unavailable: ", hook.name))), /* @__PURE__ */ h(Group, { title: `Recent item grants (${discovery.items?.length ?? 0}/100)` }, (discovery.items?.length ?? 0) === 0 ? /* @__PURE__ */ h("text", { style: { color: C.dim } }, "No item grants recorded for this save yet.") : [...discovery.items ?? []].reverse().map((entry, index) => {
      const loc = entry.location;
      const position = loc && [loc.x, loc.y, loc.z].every((v) => typeof v === "number") ? ` (${loc.x.toFixed(0)}, ${loc.y.toFixed(0)}, ${loc.z.toFixed(0)})` : "";
      const details = entry.details;
      const origin = details?.origin;
      const selected = {
        index: (discovery.items?.length ?? 0) - index,
        checkId: details?.checkId,
        timestamp: entry.timestamp,
        item: entry.item,
        source: entry.source
      };
      return /* @__PURE__ */ h("box", { key: index, style: { flexDirection: "column", gap: 2 } }, /* @__PURE__ */ h(
        Row,
        {
          label: `${entry.name} (0x${entry.item.toString(16).padStart(2, "0").toUpperCase()})`,
          value: entry.source
        }
      ), entry.itemNativeName && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Native item: ", entry.itemNativeName), /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, entry.timestamp, " - ", loc?.stage ?? "unknown stage", ", room ", loc?.room ?? "?", position && ` Link${position}`), /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Check: ", details?.checkId ?? "unknown", details?.actorType ? ` (${details.actorType})` : "", details?.chestFlag != null ? `, chest flag ${details.chestFlag}` : ""), origin && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Presentation origin: (", origin.x.toFixed(0), ", ", origin.y.toFixed(0), ", ", origin.z.toFixed(0), ")"), details?.configuredItem != null && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Configured: ", details.configuredName ?? "unknown", " (0x", details.configuredItem.toString(16).padStart(2, "0").toUpperCase(), ")"), details?.presentationItem != null && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Presented: ", details.presentationName ?? "unknown", " (0x", details.presentationItem.toString(16).padStart(2, "0").toUpperCase(), ")"), (details?.flow != null || details?.node != null) && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Dialogue flow: ", details.flow ?? "?", ", node: ", details.node ?? "?"), details?.eventAtSource?.eventId != null && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Source event ID: ", details.eventAtSource.eventId, " (runtime context)"), details?.shopCursor != null && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Shop cursor: ", details.shopCursor, " (candidate context)"), (details?.eventPartners ?? []).map((partner, partnerIndex) => /* @__PURE__ */ h("text", { key: partnerIndex, style: { color: C.dim, fontSize: T.micro } }, "Possible event partner: ", partner.name ?? `profile ${partner.profile}`, partner.actorParams != null ? `, params 0x${partner.actorParams.toString(16).padStart(8, "0").toUpperCase()}` : "", partner.x != null && partner.y != null && partner.z != null ? ` (${partner.x.toFixed(0)}, ${partner.y.toFixed(0)}, ${partner.z.toFixed(0)})` : "")), /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Vanilla: ", entry.vanilla ? `${entry.vanilla.configuredName} (configured); ${entry.vanilla.grantedName} (observed)` : "unknown"), (entry.vanillaCandidates?.length ?? 0) > 0 && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Possible vanilla observations (", entry.vanillaCandidates.length, "): ", entry.vanillaCandidates.slice(0, 4).map((candidate) => candidate.grantedName).join(", "), entry.vanillaCandidates.length > 4 ? ", ..." : "", " (not confirmed matches)"), details && /* @__PURE__ */ h(
        Button,
        {
          label: entry.vanilla || entry.baselineObservationId ? "Remove vanilla baseline" : "Mark as vanilla",
          frameWidth: 210,
          secondary: true,
          onClick: () => emit(entry.vanilla || entry.baselineObservationId ? "removeVanillaItem" : "captureVanillaItem", selected)
        }
      ));
    }))) : page === "probes" ? /* @__PURE__ */ h(React.Fragment, null, /* @__PURE__ */ h(Group, { title: "Flag discovery" }, /* @__PURE__ */ h("text", { style: { color: C.dim } }, "Configure discoveryEventBits or discoveryEventRegisters, then capture before and after the game event."), /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6, paddingTop: 4 } }, /* @__PURE__ */ h(Button, { label: "Capture before", frameWidth: 180, onClick: () => emit("captureDiscoveryBefore") }), /* @__PURE__ */ h(Button, { label: "Capture after", frameWidth: 160, onClick: () => emit("captureDiscoveryAfter") }), /* @__PURE__ */ h(
      Button,
      {
        label: "Record checkpoint",
        frameWidth: 210,
        onClick: () => emit("captureDiscoveryCheckpoint")
      }
    ), /* @__PURE__ */ h(
      Button,
      {
        label: "Clear capture",
        frameWidth: 160,
        color: C.warning,
        textColor: C.buttonText,
        onClick: () => emit("clearDiscovery")
      }
    ), /* @__PURE__ */ h(Button, { label: "Refresh", secondary: true, onClick: () => emit("refresh") }))), /* @__PURE__ */ h(Group, { title: "Current probes" }, Object.keys(probes).length === 0 ? /* @__PURE__ */ h("text", { style: { color: C.dim } }, "No probes configured. Add entries to discoveryEventBits or discoveryEventRegisters in Config.luau.") : Object.entries(probes).map(([name, probe]) => /* @__PURE__ */ h(
      Row,
      {
        key: name,
        label: `${name} (${probe.kind ?? "unknown"})`,
        value: probe.known ? String(probe.value) : probe.reason ?? "unknown"
      }
    )))) : /* @__PURE__ */ h(React.Fragment, null, /* @__PURE__ */ h(Group, { title: "Before / after" }, Object.keys({ ...before, ...after }).length === 0 ? /* @__PURE__ */ h("text", { style: { color: C.dim } }, "Capture snapshots after probes are configured.") : Object.keys({ ...before, ...after }).map((name) => {
      const beforeValue = before[name]?.known ? String(before[name].value) : "?";
      const afterValue = after[name]?.known ? String(after[name].value) : "?";
      return /* @__PURE__ */ h(
        Row,
        {
          key: name,
          label: name,
          value: `${beforeValue} -> ${afterValue}${beforeValue !== afterValue ? " *" : ""}`
        }
      );
    })), /* @__PURE__ */ h(Group, { title: "All event flags" }, /* @__PURE__ */ h(Row, { label: "Snapshot size", value: `${discovery.eventBits?.size ?? 0} bytes` }), /* @__PURE__ */ h(
      Row,
      {
        label: "Snapshot status",
        value: discovery.eventBits?.before?.known && discovery.eventBits?.after?.known ? "Captured" : "Not captured"
      }
    ), changes.length === 0 ? /* @__PURE__ */ h("text", { style: { color: C.dim } }, "No changed event-flag bytes detected.") : changes.map((change) => /* @__PURE__ */ h("box", { key: change.offset, style: { flexDirection: "column", gap: 2 } }, /* @__PURE__ */ h(
      SoundBox,
      {
        role: "button",
        onClick: () => setExpandedChangeOffset(
          expandedChangeOffset === change.offset ? null : change.offset
        )
      },
      /* @__PURE__ */ h(
        Row,
        {
          label: `Byte 0x${change.offset.toString(16).padStart(3, "0")} mask 0x${change.mask.toString(16).padStart(2, "0")}`,
          value: `0x${change.before.toString(16).padStart(2, "0")} -> 0x${change.after.toString(16).padStart(2, "0")}`
        }
      )
    ), expandedChangeOffset === change.offset && /* @__PURE__ */ h("text", { style: { color: C.dim, fontSize: T.micro } }, "Candidates:", " ", (change.bits ?? []).map(
      (bit) => `${bit.metadata?.name ?? "event-flag"} ${bit.eventFlag == null ? "n/a" : `0x${bit.eventFlag.toString(16)}`} raw ${String(bit.rawBeforeSet)} -> ${String(bit.rawAfterSet)} / native ${bit.nativePacked == null ? "unavailable" : String(bit.nativePacked)}${bit.metadata?.description ? ` - ${bit.metadata.description}` : ""}`
    ).join(", "))))), /* @__PURE__ */ h(Group, { title: `Timeline (${timeline.length}/12)` }, timeline.length === 0 ? /* @__PURE__ */ h("text", { style: { color: C.dim } }, "No timeline captures recorded.") : timeline.map((entry, index) => /* @__PURE__ */ h("box", { key: `${entry.timestamp}-${index}`, style: { flexDirection: "column", gap: 2 } }, /* @__PURE__ */ h(
      SoundBox,
      {
        role: "button",
        onClick: () => setExpandedTimelineIndex(
          expandedTimelineIndex === index ? null : index
        )
      },
      /* @__PURE__ */ h(
        Row,
        {
          label: `${index + 1}. ${entry.label ?? "Capture"} ${entry.timestamp ?? ""}`,
          value: `${entry.changes?.length ?? 0} changes`
        }
      )
    ), expandedTimelineIndex === index && (entry.changes ?? []).map((change) => /* @__PURE__ */ h(
      "text",
      {
        key: `${index}-${change.offset}`,
        style: { color: C.dim, fontSize: T.micro }
      },
      "Byte 0x",
      change.offset.toString(16).padStart(3, "0"),
      " mask 0x",
      change.mask.toString(16).padStart(2, "0"),
      ": 0x",
      change.before.toString(16).padStart(2, "0"),
      " -> 0x",
      change.after.toString(16).padStart(2, "0")
    )))))));
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Fonts.tsx
  function FontSample({ family, label, weight = 400 }) {
    return /* @__PURE__ */ h("text", { style: { color: "#eee8d4", fontFamily: family, fontSize: 16, fontWeight: weight } }, label, ": Rupee Eco / Compare Difficulties / 1.60");
  }
  function mv_Fonts() {
    const React = globalThis.__CREACT_REACT__;
    const [selectedFont, setSelectedFont] = React.useState("Raleway-Variable");
    return /* @__PURE__ */ h("box", { style: { backgroundColor: "transparent", padding: 16 } }, /* @__PURE__ */ h(Group, { title: "Font preview" }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", gap: 6, paddingBottom: 6 } }, ["Raleway-Variable", "GeistMono-Regular", "CinzelDecorative-Black", "GameCube", "Default-Regular"].map((font) => /* @__PURE__ */ h(
      Button,
      {
        key: font,
        label: font,
        compact: true,
        active: selectedFont === font,
        secondary: selectedFont !== font,
        onClick: () => setSelectedFont(font)
      }
    ))), /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4 } }, selectedFont === "Raleway-Variable" && /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4 } }, /* @__PURE__ */ h(FontSample, { family: "Raleway-Variable", label: "300 Light", weight: 300 }), /* @__PURE__ */ h(FontSample, { family: "Raleway-Variable", label: "400 Regular" }), /* @__PURE__ */ h(FontSample, { family: "Raleway-Variable", label: "600 Semibold", weight: 600 }), /* @__PURE__ */ h(FontSample, { family: "Raleway-Variable", label: "700 Bold", weight: 700 }), /* @__PURE__ */ h(FontSample, { family: "Raleway-Variable", label: "900 Black", weight: 900 })), selectedFont === "GeistMono-Regular" && /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4 } }, /* @__PURE__ */ h(FontSample, { family: "GeistMono-Regular", label: "400 Regular" }), /* @__PURE__ */ h(FontSample, { family: "GeistMono-Regular", label: "700 Bold", weight: 700 })), selectedFont === "CinzelDecorative-Black" && /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: 4 } }, /* @__PURE__ */ h(FontSample, { family: "CinzelDecorative-Black", label: "400 Regular" }), /* @__PURE__ */ h(FontSample, { family: "CinzelDecorative-Black", label: "700 Bold", weight: 700 }), /* @__PURE__ */ h(FontSample, { family: "CinzelDecorative-Black", label: "900 Black", weight: 900 })), selectedFont === "GameCube" && /* @__PURE__ */ h(FontSample, { family: "GameCube", label: "400 Regular" }), selectedFont === "Default-Regular" && /* @__PURE__ */ h(FontSample, { family: "Default-Regular", label: "400 Regular" }))));
  }

  // MyMods/mods/RupeeEco/creact/components/mTextTagHighlighting.tsx
  var INLINE_TEXT_STYLES = {
    gold: { color: C.gold }
  };
  function renderInlineText(value, baseStyle = {}) {
    if (!value) return value;
    const rendered = [];
    let cursor = 0;
    let tagIndex = 0;
    const tagPattern = /\[\[ht_([a-z][a-z0-9_]*)\]\]([\s\S]*?)\[\[\/ht_\1\]\]/g;
    let match = tagPattern.exec(value);
    const pushText = (content, style = baseStyle) => {
      if (!content) return;
      rendered.push(
        /* @__PURE__ */ h("text", { key: `inline-text-${tagIndex++}`, style }, content)
      );
    };
    while (match) {
      const [tag, styleName, content] = match;
      const start = match.index ?? 0;
      const style = INLINE_TEXT_STYLES[styleName];
      if (start > cursor) {
        pushText(value.slice(cursor, start));
      }
      if (style) {
        pushText(content, { ...baseStyle, ...style });
      } else {
        pushText(tag);
      }
      cursor = start + tag.length;
      match = tagPattern.exec(value);
    }
    if (cursor < value.length) {
      pushText(value.slice(cursor));
    }
    return rendered;
  }

  // MyMods/mods/RupeeEco/creact/views/mv_Story.tsx
  function canonLabel(entry) {
    return entry.canon ? "Canon" : "Not Canon";
  }
  function importanceLabel(entry) {
    return entry.importance === "main" ? "Main Quest" : "Side Story";
  }
  var CHARACTER_PAGE_SIZE = 8;
  function mv_Story({ chapters, characters }) {
    const React = globalThis.__CREACT_REACT__;
    const compact = compactLayout();
    const [view, setView] = React.useState("chapters");
    const [chapterIndex, setChapterIndex] = React.useState(0);
    const [selectedEntry, setSelectedEntry] = React.useState(null);
    const [selectedCharacterId, setSelectedCharacterId] = React.useState(null);
    const [selectedSegmentId, setSelectedSegmentId] = React.useState(null);
    const [hoveredCharacterId, setHoveredCharacterId] = React.useState(null);
    const [characterPage, setCharacterPage] = React.useState(0);
    const chapter = chapters[chapterIndex];
    const selected = chapter?.entries.find((entry) => entry.id === selectedEntry && entry.completed);
    const selectedCharacter = (characters ?? []).find((character) => character.id === selectedCharacterId) ?? null;
    const selectedSegment = selectedCharacter?.segments.find((segment) => segment.id === selectedSegmentId && segment.completed) ?? null;
    const characterPageCount = Math.max(1, Math.ceil(characters.length / CHARACTER_PAGE_SIZE));
    const currentCharacterPage = Math.min(characterPage, characterPageCount - 1);
    const visibleCharacters = characters.slice(
      currentCharacterPage * CHARACTER_PAGE_SIZE,
      (currentCharacterPage + 1) * CHARACTER_PAGE_SIZE
    );
    React.useEffect(() => {
      if (chapterIndex >= chapters.length) {
        setChapterIndex(Math.max(0, chapters.length - 1));
      }
      if (selectedEntry && !chapters.some((item) => item.entries.some((entry) => entry.id === selectedEntry && entry.completed))) {
        setSelectedEntry(null);
      }
    }, [chapters, chapterIndex, selectedEntry]);
    React.useEffect(() => {
      if (selectedCharacterId && !characters.some((character) => character.id === selectedCharacterId && character.known)) {
        setSelectedCharacterId(null);
        setSelectedSegmentId(null);
      }
    }, [characters, selectedCharacterId]);
    React.useEffect(() => {
      if (characterPage >= characterPageCount) {
        setCharacterPage(characterPageCount - 1);
      }
    }, [characterPage, characterPageCount]);
    const switchView = (nextView) => {
      setView(nextView);
      setSelectedEntry(null);
      setSelectedCharacterId(null);
      setSelectedSegmentId(null);
      setCharacterPage(0);
    };
    if (!chapters.length && !characters.length) {
      return /* @__PURE__ */ h("box", { style: { flexDirection: "column", padding: 16 } }, /* @__PURE__ */ h(Group, { title: "Story" }), /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.body } }, "No story entries yet."));
    }
    return /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "stretch", padding: L.viewPadding, gap: L.sectionGap, width: "100%" } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "center", justifyContent: "space-between", width: "100%", gap: L.actionGap, flexShrink: 0 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: 4, flexShrink: 0 } }, ["Chapters", "Characters"].map((tab) => {
      const isCurrent = tab === "Chapters" && view === "chapters" || tab === "Characters" && view === "characters";
      const next = tab === "Chapters" ? "chapters" : "characters";
      return /* @__PURE__ */ h(Button, { key: tab, label: tab, active: isCurrent, onClick: () => switchView(next) });
    })), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", justifyContent: "center", flexGrow: 1, flexShrink: 1 } }, view === "chapters" && chapter?.name && /* @__PURE__ */ h("text", { style: { color: C.buttonText, fontFamily: C.fontSerif, fontSize: T.metadata, fontWeight: 600, textAlign: "center" } }, chapter.name)), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", justifyContent: "flex-end", gap: L.actionGap, flexShrink: 0 } }, view === "chapters" && selected && /* @__PURE__ */ h(Button, { label: "Return", secondary: true, onClick: () => setSelectedEntry(null) }), view === "characters" && selectedCharacter && /* @__PURE__ */ h(Button, { label: "Return", secondary: true, onClick: () => setSelectedCharacterId(null) }), view === "characters" && !selectedCharacter && characterPageCount > 1 && /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", gap: L.actionGap, flexShrink: 0 } }, /* @__PURE__ */ h(
      Button,
      {
        label: "Previous",
        secondary: true,
        compact: true,
        onClick: () => setCharacterPage(Math.max(0, currentCharacterPage - 1))
      }
    ), /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata } }, currentCharacterPage + 1, " / ", characterPageCount), /* @__PURE__ */ h(
      Button,
      {
        label: "Next",
        secondary: true,
        compact: true,
        onClick: () => setCharacterPage(Math.min(characterPageCount - 1, currentCharacterPage + 1))
      }
    )))), view === "chapters" && /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: L.actionGap } }, /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata } }, "Chapter:"), chapters.map((item, index) => /* @__PURE__ */ h(
      SoundBox,
      {
        key: String(item.chapter),
        role: "button",
        onClick: () => {
          setChapterIndex(index);
          setSelectedEntry(null);
        },
        style: { paddingX: 4, paddingY: 2 }
      },
      /* @__PURE__ */ h("text", { style: { color: chapterIndex === index ? C.gold : C.dim, fontFamily: C.fontSerif, fontSize: T.body, fontWeight: chapterIndex === index ? 700 : 400 } }, item.chapter)
    ))), view === "chapters" && /* @__PURE__ */ h(React.Fragment, null, selected ? /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%", maxWidth: 1e3 } }, /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontSerif, fontSize: 28, textAlign: "left" } }, selected.title), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", justifyContent: "flex-start", gap: L.actionGap } }, /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.body, textAlign: "left" } }, canonLabel(selected)), /* @__PURE__ */ h("text", { style: { color: "#c0bdab", fontFamily: C.fontBody, fontSize: T.body, textAlign: "left" } }, importanceLabel(selected))), /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%" } }, selected.sections?.map((section, index) => /* @__PURE__ */ h(
      "box",
      {
        key: `${selected.id}-section-${index}`,
        style: { flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" }
      },
      renderInlineText(section.details, {
        color: section.completed ? "#f3eedf" : C.dim,
        fontFamily: C.fontBody,
        fontSize: 21,
        lineHeight: 1.4
      })
    )))) : /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "stretch", width: "100%" } }, chapter?.entries.map((entry, entryIndex) => /* @__PURE__ */ h("box", { key: entry.id, style: { flexDirection: "column", alignItems: "stretch", width: "100%" } }, /* @__PURE__ */ h(
      SoundBox,
      {
        role: entry.completed ? "button" : void 0,
        onClick: entry.completed ? () => setSelectedEntry(entry.id) : void 0,
        style: { flexDirection: "row", flexWrap: "wrap", alignItems: "center", gap: L.rowGap, paddingY: L.rowGap, width: "100%" }
      },
      /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata, width: 36, textAlign: "left" } }, String(entry.entry).padStart(2, "0")),
      /* @__PURE__ */ h("text", { style: { color: entry.completed ? C.text : C.dim, fontFamily: C.fontSerif, fontSize: T.body, flexGrow: 1, textAlign: "left" } }, entry.title),
      /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata, width: 100, textAlign: "left" } }, canonLabel(entry)),
      /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata, width: 116, textAlign: "left" } }, importanceLabel(entry))
    ), entryIndex < (chapter?.entries.length ?? 0) - 1 && /* @__PURE__ */ h("box", { style: { height: 1, width: "100%", backgroundColor: C.border } }))))), view === "characters" && /* @__PURE__ */ h(React.Fragment, null, selectedCharacter ? /* @__PURE__ */ h("box", { style: { position: "relative", flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%", maxWidth: 1e3 } }, /* @__PURE__ */ h("box", { style: { flexDirection: "column", gap: L.sectionGap } }, /* @__PURE__ */ h("text", { style: { color: C.text, fontFamily: C.fontSerif, fontSize: 28 } }, selectedCharacter.name), /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" } }, renderInlineText(selectedCharacter.description, { color: C.text, fontFamily: C.fontBody, fontSize: 20 })), /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" } }, renderInlineText(selectedCharacter.relevance, { color: C.dim, fontFamily: C.fontBody, fontSize: 20 }))), /* @__PURE__ */ h("box", { style: { height: 1, width: "100%", backgroundColor: C.border, marginTop: L.sectionGap, marginBottom: L.sectionGap } }), /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "stretch", gap: L.sectionGap, width: "100%" } }, selectedCharacter.segments.map((segment) => /* @__PURE__ */ h(
      SoundBox,
      {
        key: segment.id,
        role: segment.completed ? "button" : void 0,
        onClick: segment.completed ? () => setSelectedSegmentId(selectedSegmentId === segment.id ? null : segment.id) : void 0,
        style: { flexDirection: "column", alignItems: "stretch", gap: 4, paddingY: 6, width: "100%" }
      },
      /* @__PURE__ */ h("text", { style: { color: segment.completed ? C.text : C.dim, fontFamily: C.fontSerif, fontSize: T.body, textAlign: "left" } }, segment.title),
      selectedSegmentId === segment.id && segment.completed && segment.details && /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "flex-start", width: "100%" } }, renderInlineText(segment.details, { color: C.text, fontFamily: C.fontBody, fontSize: 20, textAlign: "left" }))
    )))) : /* @__PURE__ */ h("box", { style: { flexDirection: "column", alignItems: "stretch", gap: L.rowGap, width: "100%" } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", flexWrap: "wrap", alignItems: "stretch", gap: L.rowGap, width: "100%" } }, visibleCharacters.map((character, characterIndex) => /* @__PURE__ */ h(
      SoundBox,
      {
        key: character.id,
        role: character.known ? "button" : void 0,
        onClick: character.known ? () => {
          setSelectedCharacterId(character.id);
          setSelectedSegmentId(null);
        } : void 0,
        onPointerEnter: character.known ? () => setHoveredCharacterId(character.id) : void 0,
        onPointerLeave: character.known ? () => setHoveredCharacterId(null) : void 0,
        style: {
          flexDirection: "column",
          width: compact ? "47%" : "23.5%",
          minHeight: 212,
          backgroundColor: hoveredCharacterId === character.id ? C.panel : C.card,
          borderColor: hoveredCharacterId === character.id ? C.gold : C.border,
          borderWidth: 1,
          borderRadius: 0
        }
      },
      /* @__PURE__ */ h("box", { style: { height: 168, width: "100%", backgroundColor: C.panel } }),
      /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", gap: L.actionGap, paddingX: L.rowGap, paddingY: L.actionGap, flexWrap: "wrap" } }, /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontSerif, fontSize: T.metadata, width: 28, textAlign: "left" } }, String(currentCharacterPage * CHARACTER_PAGE_SIZE + characterIndex + 1).padStart(2, "0")), /* @__PURE__ */ h("text", { style: { color: character.known ? C.text : C.dim, fontFamily: C.fontSerif, fontSize: T.metadata, fontWeight: character.known ? 700 : 400, textAlign: "left", flexGrow: 1 } }, character.known ? character.name : "???"))
    ))))));
  }

  // MyMods/mods/RupeeEco/creact/panel.tsx
  function Panel({ state, emit }) {
    const settings = state.settings ?? {};
    const devTools = settings.devTools === true;
    const requestedTab = state.tab ?? "intro";
    const tab = !devTools && ["story", "flags", "debug", "fonts"].includes(requestedTab) ? "intro" : requestedTab;
    const danger = state.danger ?? {};
    const scaling = state.scaling ?? {};
    const save = state.save ?? {};
    const categories = state.progressionCategories ?? [];
    const quests = state.quests ?? [];
    const profiles = state.saveProfiles ?? [];
    const difficultyIcons = state.difficultyIcons ?? {};
    const difficultyData = state.difficultyData ?? {};
    const difficulty = state.difficulty ?? "normal";
    const settingsTab = state.settingsTab ?? "breakdown";
    const discovery = state.discovery ?? {};
    const stats = state.stats ?? {};
    const global = state.globalStats ?? {};
    const sourceBreakdown = state.sourceBreakdown ?? [];
    const story = state.story ?? [];
    const characters = state.characters ?? [];
    const nav = ["intro", "quests", "stats", "settings", "import"];
    if (devTools) nav.push("story", "flags", "debug", "fonts");
    const setTab = (value) => emit("setTab", { value });
    const body = tab === "intro" ? /* @__PURE__ */ h(mv_Intro, { intro: state.intro ?? {} }) : tab === "story" ? /* @__PURE__ */ h(mv_Story, { chapters: story, characters }) : tab === "quests" ? /* @__PURE__ */ h(mv_Quests, { quests }) : tab === "stats" ? /* @__PURE__ */ h(mv_Stats, { stats, global, sourceBreakdown, emit }) : tab === "settings" ? /* @__PURE__ */ h(
      mv_Settings,
      {
        difficulty,
        difficultyIcons,
        difficultyData,
        settingsTab,
        scaling,
        settings,
        identity: state.identity ?? {},
        saveKey: `${save.fileNo ?? ""}:${save.fileName ?? ""}`,
        categories,
        emit
      }
    ) : tab === "flags" ? /* @__PURE__ */ h(mv_Discovery, { discovery, emit }) : tab === "import" ? /* @__PURE__ */ h(mv_Import, { profiles, emit }) : tab === "debug" ? /* @__PURE__ */ h(mv_Debug, { emit }) : tab === "fonts" ? /* @__PURE__ */ h(mv_Fonts, null) : /* @__PURE__ */ h(mv_Intro, { intro: state.intro ?? {} });
    return /* @__PURE__ */ h(
      "box",
      {
        key: tab,
        style: {
          flexDirection: "column",
          padding: L.viewPadding,
          gap: 10,
          backgroundColor: "transparent",
          width: "100%",
          fontFamily: C.fontBody
        }
      },
      /* @__PURE__ */ h("box", { style: { flexDirection: "row", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: L.rowGap } }, /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", flexWrap: "wrap", gap: L.actionGap } }, nav.map((item) => /* @__PURE__ */ h(
        Button,
        {
          key: item,
          label: item[0].toUpperCase() + item.slice(1),
          frameWidth: 104,
          active: tab === item,
          onClick: () => setTab(item)
        }
      ))), /* @__PURE__ */ h("box", { style: { flexDirection: "row", alignItems: "center", gap: L.actionGap } }, /* @__PURE__ */ h("box", { style: { width: 1, height: 24, backgroundColor: C.border } }), /* @__PURE__ */ h("text", { style: { color: C.dim, fontFamily: C.fontBody, fontSize: T.metadata } }, save.active ? "Active save" : "No active save"))),
      /* @__PURE__ */ h("box", { style: { flexDirection: "column", width: "100%" } }, body)
    );
  }
  globalThis.__cr_mod_register("idRupeeEco", { Panel, title: "Rupee Eco" });
})();

(() => {
  // MyMods/PanelBuilds/RupeeEco/theme.ts
  function layoutScale() {
    const layout = globalThis.__CR_MOD_UI__?.layout;
    if (!layout || layout.width <= 0 || layout.height <= 0) return 0.9;
    return Math.max(0.7, Math.min(4, Math.min(layout.width / 900, layout.height / 620) * 1.25)) * 0.9;
  }
  var T = {
    micro: 14,
    metadata: 16,
    body: 18,
    heading: 20,
    lead: 24
  };

  // MyMods/PanelBuilds/RupeeEco/jsx.ts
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

  // MyMods/PanelBuilds/RupeeEco/popup.tsx
  function notificationPx(value) {
    const height = globalThis.__cr_viewport?.height;
    const viewportHeight = typeof height === "number" && height > 0 ? height : 1080;
    return value * (viewportHeight / 1080) / layoutScale();
  }
  function Panel({ state }) {
    const game = state.gambling;
    const notification = state.notification;
    if (!game && !notification?.message) return null;
    return /* @__PURE__ */ h("box", { style: { position: "absolute", left: 0, top: 0, width: "100%", height: "100%" } }, notification?.message && /* @__PURE__ */ h("box", { style: { position: "absolute", top: notificationPx(72), left: 0, width: "100%", alignItems: "center" } }, /* @__PURE__ */ h("box", { style: {
      width: "36%",
      minHeight: notificationPx(145),
      paddingX: notificationPx(28),
      paddingTop: notificationPx(30),
      paddingBottom: notificationPx(18),
      gap: notificationPx(10),
      flexDirection: "column",
      backgroundColor: "#0d1a12",
      borderColor: "#c9a84c",
      borderWidth: notificationPx(3),
      borderRadius: notificationPx(6)
    } }, notification.eventType && /* @__PURE__ */ h("box", { style: {
      position: "absolute",
      left: notificationPx(22),
      top: notificationPx(-16),
      paddingX: notificationPx(10),
      backgroundColor: "#0d1a12"
    } }, /* @__PURE__ */ h("text", { style: { color: "#e5c875", fontFamily: "Raleway-Variable", fontSize: notificationPx(24) } }, notification.eventType)), /* @__PURE__ */ h("text", { style: { color: "#eee8d4", fontFamily: "Raleway-Variable", fontSize: notificationPx(38) } }, notification.message), notification.action && /* @__PURE__ */ h("text", { style: {
      color: "#e5c875",
      fontFamily: "Raleway-Variable",
      fontSize: notificationPx(28),
      width: "100%",
      textAlign: "right"
    } }, notification.action))), game && /* @__PURE__ */ h("box", { style: { position: "absolute", left: 0, top: 0, width: "100%", height: "100%", justifyContent: "center", alignItems: "center" } }, /* @__PURE__ */ h("box", { style: {
      width: 520,
      padding: 24,
      gap: 12,
      flexDirection: "column",
      backgroundColor: "#15121f",
      borderColor: "#d8b962",
      borderWidth: 2,
      borderRadius: 8
    } }, /* @__PURE__ */ h("text", { style: { color: "#f6d77e", fontSize: 24 } }, game.title), /* @__PURE__ */ h("text", { style: { color: "#ffffff", fontSize: 17 } }, game.message), game.choices?.map((choice, index) => /* @__PURE__ */ h("text", { key: choice, style: { color: index + 1 === game.selected ? "#f6d77e" : "#bcb7c9", fontSize: 18 } }, index + 1 === game.selected ? "> " : "   ", choice)), /* @__PURE__ */ h("text", { style: { color: "#bcb7c9", fontSize: 14 } }, game.hint))));
  }
  globalThis.__cr_mod_register_popup("idRupeeEco", { Panel, title: "Gambling" });
})();

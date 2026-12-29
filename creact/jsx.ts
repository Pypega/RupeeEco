import { layoutScale, T } from "./theme";

const scaledStyleProperties = new Set([
  "width", "height", "minWidth", "minHeight", "maxWidth", "maxHeight",
  "top", "right", "bottom", "left", "gap", "rowGap", "columnGap",
  "padding", "paddingX", "paddingY", "paddingLeft", "paddingRight", "paddingTop", "paddingBottom",
  "margin", "marginX", "marginY", "marginLeft", "marginRight", "marginTop", "marginBottom",
  "borderWidth", "borderRadius", "fontSize", "letterSpacing",
]);

export function h(type: any, props: Record<string, any> | null, ...children: any[]) {
  const next = { ...(props ?? {}) };
  const key = next.key ?? null;
  delete next.key;
  if (typeof type === "string") {
    const style: Record<string, any> = { ...(next.style ?? {}) };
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
  return { $$typeof: Symbol.for("react.transitional.element"), type, key, props: next };
}

import { h } from "../jsx";
import { C } from "../theme";

const INLINE_TEXT_STYLES: Record<string, Record<string, string | number>> = {
    gold: { color: C.gold },
};

export function renderInlineText(value?: string, baseStyle: Record<string, string | number> = {}) {
    if (!value) return value;

    const rendered: any[] = [];
    let cursor = 0;
    let tagIndex = 0;
    const tagPattern = /\[\[ht_([a-z][a-z0-9_]*)\]\]([\s\S]*?)\[\[\/ht_\1\]\]/g;
    let match = tagPattern.exec(value);
    const pushText = (content: string, style: Record<string, string | number> = baseStyle) => {
        if (!content) return;
        rendered.push(
            <text key={`inline-text-${tagIndex++}`} style={style}>
                {content}
            </text>,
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
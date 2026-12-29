import { h } from "../jsx";
import { C, T } from "../theme";
import { Group, Row, Button } from "../components/mcontrol";
import { SoundBox } from "../components/uiSound";
import type { Discovery } from "../types";

export function mv_Discovery({
  discovery,
  emit,
}: {
  discovery: Discovery;
  emit: (action: string, data?: Record<string, any>) => void;
}) {
  const probes = discovery.probes ?? {};
  const before = discovery.before ?? {};
  const after = discovery.after ?? {};
  const changes = discovery.eventBits?.changes ?? [];
  const timeline = discovery.timeline ?? [];
  const React = globalThis.__CREACT_REACT__;
  const [page, setPage] = React.useState<"probes" | "records" | "items">("probes");
  const [expandedChangeOffset, setExpandedChangeOffset] = React.useState<number | null>(null);
  const [expandedTimelineIndex, setExpandedTimelineIndex] = React.useState<number | null>(null);
  return (
    <box style={{ backgroundColor: "transparent", padding: 16 }}>
      <box style={{ flexDirection: "row", alignItems: "center", gap: 6, paddingBottom: 8 }}>
        <Button label="Probes" active={page === "probes"} onClick={() => setPage("probes")} />
        <Button label="Records" active={page === "records"} onClick={() => setPage("records")} />
        <Button label="Items" active={page === "items"} onClick={() => setPage("items")} />
      </box>
      {page === "items" ? (
        <>
          <Group title="Item pickup discovery">
            <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, paddingTop: 4 }}>
              <Button label={`Coordinates: ${discovery.itemCoordinates ? "ON" : "OFF"}`} frameWidth={200}
                active={discovery.itemCoordinates} onClick={() => emit("setItemDiscoveryOption",
                  { key: "itemDiscoveryCoordinates", value: !discovery.itemCoordinates })} />
              <Button label={`Auto export: ${discovery.itemAutoExport ? "ON" : "OFF"}`} frameWidth={200}
                active={discovery.itemAutoExport} onClick={() => emit("setItemDiscoveryOption",
                  { key: "itemDiscoveryAutoExport", value: !discovery.itemAutoExport })} />
              <Button label={`Vanilla run: ${discovery.itemStatus?.vanillaCapture ? "ON" : "OFF"}`} frameWidth={200}
                active={discovery.itemStatus?.vanillaCapture} onClick={() => emit("setVanillaCapture",
                  { value: !discovery.itemStatus?.vanillaCapture })} />
              <Button label="Export JSON" frameWidth={150} onClick={() => emit("exportItemDiscovery")} />
              <Button label="Clear item records" frameWidth={200} color={C.warning}
                textColor={C.buttonText} onClick={() => emit("clearItemDiscovery")} />
              <Button label="Refresh" secondary onClick={() => emit("refresh")} />
            </box>
            <Row label="Session ID" value={discovery.itemStatus?.sessionId ?? "No active save"} />
            {discovery.itemMessage && <text style={{ color: C.warning }}>{discovery.itemMessage}</text>}
            {discovery.itemBaselineMessage && <text style={{ color: C.warning }}>{discovery.itemBaselineMessage}</text>}
            {discovery.itemExportMessage && <text style={{ color: C.warning }}>{discovery.itemExportMessage}</text>}
            {discovery.itemStatus?.vanillaMessage && <text style={{ color: C.warning }}>{discovery.itemStatus.vanillaMessage}</text>}
            {(["chest", "pickup", "presented", "dialogue"] as const).map((source) => (
              <Row key={source} label={`${source} detection`}
                value={discovery.itemStatus?.capabilities?.[source] ? "Registered" : "Unavailable"} />
            ))}
            {(discovery.itemStatus?.hooks ?? []).filter((hook) => !hook.available).map((hook) => (
              <text key={hook.name} style={{ color: C.warning }}>Unavailable: {hook.name}</text>
            ))}
          </Group>
          <Group title={`Recent item grants (${discovery.items?.length ?? 0}/100)`}>
            {(discovery.items?.length ?? 0) === 0 ? (
              <text style={{ color: C.dim }}>No item grants recorded for this save yet.</text>
            ) : (
              [...(discovery.items ?? [])].reverse().map((entry, index) => {
                const loc = entry.location;
                const position = loc && [loc.x, loc.y, loc.z].every((v) => typeof v === "number")
                  ? ` (${loc.x!.toFixed(0)}, ${loc.y!.toFixed(0)}, ${loc.z!.toFixed(0)})` : "";
                const details = entry.details;
                const origin = details?.origin;
                const selected = {
                  index: (discovery.items?.length ?? 0) - index,
                  checkId: details?.checkId,
                  timestamp: entry.timestamp,
                  item: entry.item,
                  source: entry.source,
                };
                return (
                  <box key={index} style={{ flexDirection: "column", gap: 2 }}>
                    <Row label={`${entry.name} (0x${entry.item.toString(16).padStart(2, "0").toUpperCase()})`}
                      value={entry.source} />
                    {entry.itemNativeName && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Native item: {entry.itemNativeName}
                    </text>}
                    <text style={{ color: C.dim, fontSize: T.micro }}>
                      {entry.timestamp} - {loc?.stage ?? "unknown stage"}, room {loc?.room ?? "?"}
                      {position && ` Link${position}`}
                    </text>
                    <text style={{ color: C.dim, fontSize: T.micro }}>
                      Check: {details?.checkId ?? "unknown"}{details?.actorType ? ` (${details.actorType})` : ""}
                      {details?.chestFlag != null ? `, chest flag ${details.chestFlag}` : ""}
                    </text>
                    {origin && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Presentation origin: ({origin.x.toFixed(0)}, {origin.y.toFixed(0)}, {origin.z.toFixed(0)})
                    </text>}
                    {details?.configuredItem != null && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Configured: {details.configuredName ?? "unknown"} (0x{details.configuredItem.toString(16).padStart(2, "0").toUpperCase()})
                    </text>}
                    {details?.presentationItem != null && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Presented: {details.presentationName ?? "unknown"} (0x{details.presentationItem.toString(16).padStart(2, "0").toUpperCase()})
                    </text>}
                    {(details?.flow != null || details?.node != null) && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Dialogue flow: {details.flow ?? "?"}, node: {details.node ?? "?"}
                    </text>}
                    {details?.eventAtSource?.eventId != null && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Source event ID: {details.eventAtSource.eventId} (runtime context)
                    </text>}
                    {details?.shopCursor != null && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Shop cursor: {details.shopCursor} (candidate context)
                    </text>}
                    {(details?.eventPartners ?? []).map((partner, partnerIndex) => (
                      <text key={partnerIndex} style={{ color: C.dim, fontSize: T.micro }}>
                        Possible event partner: {partner.name ?? `profile ${partner.profile}`}
                        {partner.actorParams != null ? `, params 0x${partner.actorParams.toString(16).padStart(8, "0").toUpperCase()}` : ""}
                        {partner.x != null && partner.y != null && partner.z != null
                          ? ` (${partner.x.toFixed(0)}, ${partner.y.toFixed(0)}, ${partner.z.toFixed(0)})` : ""}
                      </text>
                    ))}
                    <text style={{ color: C.dim, fontSize: T.micro }}>
                      Vanilla: {entry.vanilla ? `${entry.vanilla.configuredName} (configured); ${entry.vanilla.grantedName} (observed)` : "unknown"}
                    </text>
                    {(entry.vanillaCandidates?.length ?? 0) > 0 && <text style={{ color: C.dim, fontSize: T.micro }}>
                      Possible vanilla observations ({entry.vanillaCandidates!.length}): {entry.vanillaCandidates!.slice(0, 4).map(candidate => candidate.grantedName).join(", ")}
                      {entry.vanillaCandidates!.length > 4 ? ", ..." : ""} (not confirmed matches)
                    </text>}
                    {details && (
                      <Button
                        label={entry.vanilla || entry.baselineObservationId ? "Remove vanilla baseline" : "Mark as vanilla"}
                        frameWidth={210}
                        secondary
                        onClick={() => emit(entry.vanilla || entry.baselineObservationId ? "removeVanillaItem" : "captureVanillaItem", selected)}
                      />
                    )}
                  </box>
                );
              })
            )}
          </Group>
        </>
      ) : page === "probes" ? (
        <>
          <Group title="Flag discovery">
            <text style={{ color: C.dim }}>
              Configure discoveryEventBits or discoveryEventRegisters, then capture before and after the
              game event.
            </text>
            <box style={{ flexDirection: "row", flexWrap: "wrap", gap: 6, paddingTop: 4 }}>
              <Button label="Capture before" frameWidth={180} onClick={() => emit("captureDiscoveryBefore")} />
              <Button label="Capture after" frameWidth={160} onClick={() => emit("captureDiscoveryAfter")} />
              <Button
                label="Record checkpoint"
                frameWidth={210}
                onClick={() => emit("captureDiscoveryCheckpoint")}
              />
              <Button
                label="Clear capture"
                frameWidth={160}
                color={C.warning}
                textColor={C.buttonText}
                onClick={() => emit("clearDiscovery")}
              />
              <Button label="Refresh" secondary onClick={() => emit("refresh")} />
            </box>
          </Group>
          <Group title="Current probes">
            {Object.keys(probes).length === 0 ? (
              <text style={{ color: C.dim }}>
                No probes configured. Add entries to discoveryEventBits or discoveryEventRegisters in
                Config.luau.
              </text>
            ) : (
              Object.entries(probes).map(([name, probe]) => (
                <Row
                  key={name}
                  label={`${name} (${probe.kind ?? "unknown"})`}
                  value={probe.known ? String(probe.value) : (probe.reason ?? "unknown")}
                />
              ))
            )}
          </Group>
        </>
      ) : (
        <>
          <Group title="Before / after">
            {Object.keys({ ...before, ...after }).length === 0 ? (
              <text style={{ color: C.dim }}>Capture snapshots after probes are configured.</text>
            ) : (
              Object.keys({ ...before, ...after }).map((name) => {
                const beforeValue = before[name]?.known ? String(before[name].value) : "?";
                const afterValue = after[name]?.known ? String(after[name].value) : "?";
                return (
                  <Row
                    key={name}
                    label={name}
                    value={`${beforeValue} -> ${afterValue}${beforeValue !== afterValue ? " *" : ""}`}
                  />
                );
              })
            )}
          </Group>
          <Group title="All event flags">
            <Row label="Snapshot size" value={`${discovery.eventBits?.size ?? 0} bytes`} />
            <Row
              label="Snapshot status"
              value={
                discovery.eventBits?.before?.known && discovery.eventBits?.after?.known
                  ? "Captured"
                  : "Not captured"
              }
            />
            {changes.length === 0 ? (
              <text style={{ color: C.dim }}>No changed event-flag bytes detected.</text>
            ) : (
              changes.map((change) => (
                <box key={change.offset} style={{ flexDirection: "column", gap: 2 }}>
                  <SoundBox
                    role="button"
                    onClick={() =>
                      setExpandedChangeOffset(
                        expandedChangeOffset === change.offset ? null : change.offset,
                      )
                    }
                  >
                    <Row
                      label={`Byte 0x${change.offset.toString(16).padStart(3, "0")} mask 0x${change.mask.toString(16).padStart(2, "0")}`}
                      value={`0x${change.before.toString(16).padStart(2, "0")} -> 0x${change.after.toString(16).padStart(2, "0")}`}
                    />
                  </SoundBox>
                  {expandedChangeOffset === change.offset && (
                    <text style={{ color: C.dim, fontSize: T.micro }}>
                      Candidates:{" "}
                      {(change.bits ?? [])
                        .map(
                          (bit) =>
                            `${bit.metadata?.name ?? "event-flag"} ${bit.eventFlag == null ? "n/a" : `0x${bit.eventFlag.toString(16)}`} raw ${String(bit.rawBeforeSet)} -> ${String(bit.rawAfterSet)} / native ${bit.nativePacked == null ? "unavailable" : String(bit.nativePacked)}${bit.metadata?.description ? ` - ${bit.metadata.description}` : ""}`,
                        )
                        .join(", ")}
                    </text>
                  )}
                </box>
              ))
            )}
          </Group>
          <Group title={`Timeline (${timeline.length}/12)`}>
            {timeline.length === 0 ? (
              <text style={{ color: C.dim }}>No timeline captures recorded.</text>
            ) : (
              timeline.map((entry, index) => (
                <box key={`${entry.timestamp}-${index}`} style={{ flexDirection: "column", gap: 2 }}>
                  <SoundBox
                    role="button"
                    onClick={() =>
                      setExpandedTimelineIndex(
                        expandedTimelineIndex === index ? null : index,
                      )
                    }
                  >
                    <Row
                      label={`${index + 1}. ${entry.label ?? "Capture"} ${entry.timestamp ?? ""}`}
                      value={`${entry.changes?.length ?? 0} changes`}
                    />
                  </SoundBox>
                  {expandedTimelineIndex === index &&
                    (entry.changes ?? []).map((change) => (
                      <text
                        key={`${index}-${change.offset}`}
                        style={{ color: C.dim, fontSize: T.micro }}
                      >
                        Byte 0x{change.offset.toString(16).padStart(3, "0")} mask 0x
                        {change.mask.toString(16).padStart(2, "0")}: 0x
                        {change.before.toString(16).padStart(2, "0")} -&gt; 0x
                        {change.after.toString(16).padStart(2, "0")}
                      </text>
                    ))}
                </box>
              ))
            )}
          </Group>
        </>
      )}
    </box>
  );
}

import { h } from "../jsx";
import { C } from "../theme";
import { Group, Button } from "../components/mcontrol";

export function mv_Debug({ emit }: { emit: (action: string, data?: Record<string, any>) => void }) {
  return (
    <box style={{ backgroundColor: "transparent", padding: 16 }}>
      <Group title="Rupees">
        <Button label="+50" onClick={() => emit("debugRupees", { amount: 50 })} />
        <Button
          label="-50"
          color={C.warning}
          textColor={C.buttonText}
          onClick={() => emit("debugRupees", { amount: -50 })}
        />
      </Group>
      <Group title="Health">
        <Button label="3 hearts" onClick={() => emit("debugHearts", { hearts: 3 })} />
        <Button label="5 hearts" onClick={() => emit("debugHearts", { hearts: 5 })} />
        <Button label="7 hearts" onClick={() => emit("debugHearts", { hearts: 7 })} />
        <Button
          label="1 damage"
          color={C.warning}
          textColor={C.buttonText}
          onClick={() => emit("debugDamage", { amount: 1 })}
        />
        <Button
          label="4 damage"
          color={C.warning}
          textColor={C.buttonText}
          onClick={() => emit("debugDamage", { amount: 4 })}
        />
        <Button
          label="12 damage"
          color={C.danger}
          onClick={() => emit("debugDamage", { amount: 12 })}
        />
      </Group>
      <Group title="Heart container test">
        <text style={{ color: C.danger, fontFamily: C.fontBody }}>
          Use a backup save in an open area. Pickup marks this stage's heart as collected.
        </text>
        <text style={{ color: C.dim, fontFamily: C.fontBody }}>
          It may not appear if this stage's heart was already collected.
        </text>
        <Button
          label="Spawn heart container"
          frameWidth={220}
          color={C.warning}
          onClick={() => emit("debugSpawnHeartContainer")}
        />
      </Group>
    </box>
  );
}

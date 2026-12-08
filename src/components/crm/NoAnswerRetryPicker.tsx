import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useT } from "@/lib/i18n";
import type { RetryMode, RetrySlot } from "@/lib/no-answer-cadence";

export type RetryPick = { mode: RetryMode; slot: RetrySlot; time: string; customAt: string };
export const DEFAULT_RETRY_PICK: RetryPick = {
  mode: "plus2",
  slot: "morning",
  time: "",
  customAt: "",
};

/** Missed-call retry choice. The server applies the 3-attempt rule and closed days. */
export function NoAnswerRetryPicker({
  value,
  onChange,
}: {
  value: RetryPick;
  onChange: (v: RetryPick) => void;
}) {
  const t = useT();
  const modes: { key: RetryMode; label: { bn: string; en: string } }[] = [
    { key: "plus1", label: { bn: "+১ দিন", en: "+1 day" } },
    { key: "plus2", label: { bn: "+২ দিন", en: "+2 days" } },
    { key: "custom", label: { bn: "নিজে তারিখ ও সময়", en: "Custom Date & Time" } },
  ];
  const slots: { key: RetrySlot; label: { bn: string; en: string } }[] = [
    { key: "morning", label: { bn: "সকাল", en: "Morning" } },
    { key: "afternoon", label: { bn: "দুপুর", en: "Afternoon" } },
    { key: "evening", label: { bn: "সন্ধ্যা", en: "Evening" } },
    { key: "custom", label: { bn: "নিজে সময়", en: "Custom Time" } },
  ];
  const minLocal = new Date(Date.now() - new Date().getTimezoneOffset() * 60_000)
    .toISOString()
    .slice(0, 16);
  return (
    <div className="space-y-2 rounded-lg border p-3">
      <Label className="text-xs font-semibold">
        {t({ bn: "আবার কখন কল করবেন?", en: "When should we call again?" })}
      </Label>
      <div className="flex flex-wrap gap-1.5" role="group">
        {modes.map((m) => (
          <Button
            key={m.key}
            type="button"
            size="sm"
            variant={value.mode === m.key ? "default" : "outline"}
            aria-pressed={value.mode === m.key}
            onClick={() => onChange({ ...value, mode: m.key })}
          >
            {t(m.label)}
          </Button>
        ))}
      </div>
      {value.mode === "custom" ? (
        <Input
          type="datetime-local"
          min={minLocal}
          value={value.customAt}
          onChange={(e) => onChange({ ...value, customAt: e.target.value })}
          aria-label={t({ bn: "তারিখ ও সময়", en: "Date and time" })}
        />
      ) : (
        <div
          className="flex flex-wrap items-center gap-1.5"
          role="group"
          aria-label={t({ bn: "পছন্দের সময়", en: "Preferred time" })}
        >
          {slots.map((s) => (
            <Button
              key={s.key}
              type="button"
              size="sm"
              variant={value.slot === s.key ? "secondary" : "outline"}
              aria-pressed={value.slot === s.key}
              onClick={() => onChange({ ...value, slot: s.key })}
            >
              {t(s.label)}
            </Button>
          ))}
          {value.slot === "custom" ? (
            <Input
              type="time"
              className="h-8 w-28"
              value={value.time}
              onChange={(e) => onChange({ ...value, time: e.target.value })}
              aria-label={t({ bn: "সময়", en: "Time" })}
            />
          ) : null}
        </div>
      )}
      <details className="text-[11px] text-muted-foreground">
        <summary className="cursor-pointer">
          {t({ bn: "তিনবারের নিয়ম", en: "How three attempts work" })}
        </summary>
        <ul className="mt-1 list-disc space-y-0.5 pl-4">
          {[
            {
              bn: "১ম বার না ধরলে ২ ঘণ্টা পর আবার আসবে (বিকেল ৫টার পরে হলে পরের কর্মদিবস সকালে)।",
              en: "1st miss: returns 2 hours later (next working morning if after 5 PM).",
            },
            {
              bn: "২য় বার না ধরলে এখানে বেছে নেওয়া সময় — সর্বোচ্চ ৪৮ ঘণ্টা।",
              en: "2nd miss: the time chosen here, at most 48 hours.",
            },
            {
              bn: "৩য় বার হলে সাড়াহীন তালিকায় যাবে, ৭ দিন পর ফিরবে। লিড আপনার কাছেই থাকবে।",
              en: "3rd miss: moves to the unresponsive list and returns after 7 days. It stays yours.",
            },
          ].map((line) => (
            <li key={line.en} lang="bn">
              {t(line)}
            </li>
          ))}
        </ul>
      </details>
    </div>
  );
}

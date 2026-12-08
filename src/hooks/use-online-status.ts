import { useEffect, useState } from "react";

/**
 * Whether this device currently has a network connection.
 *
 * `navigator.onLine` alone is not enough for a sales floor: a phone shows as online
 * while connected to an office Wi-Fi that has lost its internet, and a shared hotspot
 * that is up but blocked looks identical to a working one. The header badge used to
 * be a permanent green dot, so an agent with no data saw "Live" and assumed the desk
 * was working.
 *
 * This adds two cheap corroborations on top of `navigator.onLine`:
 *   - `online` / `offline` events (the instant answer)
 *   - a re-check when the tab is shown again, because a phone that slept can come back
 *     with a stale flag
 *
 * It still cannot prove the server is reachable — that is what the query layer and the
 * offline bar are for. It only refuses to say "connected" when the device knows it is
 * not.
 */
export function useOnlineStatus(): boolean {
  // Server render has no navigator; assume online so the first paint is not a lie
  // about a problem that has not happened yet.
  const [online, setOnline] = useState(true);

  useEffect(() => {
    const read = () => setOnline(typeof navigator === "undefined" ? true : navigator.onLine);
    read();

    window.addEventListener("online", read);
    window.addEventListener("offline", read);
    // A backgrounded phone tab does not reliably fire `online`; re-read when it wakes.
    document.addEventListener("visibilitychange", read);

    return () => {
      window.removeEventListener("online", read);
      window.removeEventListener("offline", read);
      document.removeEventListener("visibilitychange", read);
    };
  }, []);

  return online;
}

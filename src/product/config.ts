import { SunnyDrawdf7bAbi, SunnyDrawdf7bAddress } from "../contracts";
import { chain } from "../lib/chain";
import { toHex } from "viem";
import type { Action, Field, Snapshot } from "./types";
import { amount, integer, text, walletAddress } from "./types";

export const address = SunnyDrawdf7bAddress[chain.id];
export const abi = SunnyDrawdf7bAbi;
export const display = {
  "note": "The draw uses the hash of a future Celo block fixed at publication. Anyone can reveal it within 256 blocks after that block. Block producers can influence hashes, and one person can use multiple wallets. If the reveal window expires, the draw is void. The library society supplies the physical prize.",
  "empty": "No entry is shown for this wallet yet.",
  "ledger": "Draw slips",
  "actionTitle": "Draw counter",
  "metricLabels": [
    "Entries",
    "Draw block",
    "Current block"
  ],
  "units": [
    "count",
    "block",
    "block"
  ],
  "states": [
    "Entered",
    "Winning slip",
    "Draw expired"
  ],
  "mark": "✹"
};
export function actions(data: Snapshot, account: string): Action[] {
  if (data.metrics[3] === 1n) return [{ button: "Enter free draw", done: "Draw entry recorded", method: "mint" }];
  if (data.metrics[3] === 2n) return [{ button: "Reveal winning slip", done: "Draw revealed", method: "reveal" }];
  return [];
}

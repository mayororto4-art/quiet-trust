import { QuietTrust1383Abi, QuietTrust1383Address } from "../contracts";
import { chain } from "../lib/chain";
import { toHex } from "viem";
import type { Action, Field, Snapshot } from "./types";
import { amount, integer, text, walletAddress } from "./types";

export const address = QuietTrust1383Address[chain.id];
export const abi = QuietTrust1383Abi;
export const display = {
  "note": "The payer or optional arbiter can release. The recipient or arbiter can refund. After seven days the payer can refund too, unless the deal has already settled.",
  "empty": "Connect your wallet to see the deals you’re part of.",
  "ledger": "Deals for your wallet",
  "actionTitle": "Escrow instructions",
  "metricLabels": [
    "Deals on Celo",
    "Recent funded deals"
  ],
  "rowUnit": "gd",
  "states": [
    "",
    "Funded",
    "Released",
    "Refunded"
  ],
  "mark": "⇄"
};
export function actions(data: Snapshot, account: string): Action[] {
  const result: Action[] = [{ button: "Fund deal", done: "Deal funded", method: "createDeal",
    fields: [{ key: "person", label: "Recipient wallet", kind: "address", example: "0x…" }, { key: "amount", label: "Amount (G$)", kind: "amount", example: "100" }, { key: "arbiter", label: "Arbiter wallet", kind: "address", optional: true }],
    args: (v) => [walletAddress(v.person), walletAddress(v.arbiter, true), amount(v.amount), data.metrics[3] + 604800n],
    spend: (v) => amount(v.amount) }];
  if (data.metrics[2]) result.push(
    { button: "Release payment", done: "Payment released", method: "release", fields: [{ key: "id", label: "Record number", kind: "integer", example: "1" }], args: (v) => [integer(v.id)] },
    { button: "Refund deal", done: "Deal refunded", method: "refund", fields: [{ key: "id", label: "Record number", kind: "integer", example: "1" }], args: (v) => [integer(v.id)] });
  return result;
}

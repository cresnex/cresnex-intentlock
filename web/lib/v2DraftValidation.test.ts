import test from "node:test";
import assert from "node:assert/strict";
import {validateV2Draft, type DraftFields} from "./v2DraftValidation.ts";
const a="0x0000000000000000000000000000000000000001";
const valid: DraftFields={module:0,callTarget:a,primary:a,secondary:"",auxiliary:"",recipient:a,calldata:"0x",secondTarget:"",secondCalldata:"0x",maximum:"0",minimum:"0",tokenId:"0",selector:"0x00000000",chainId:31337,agent:a};
test("valid transfer draft allows zero amounts and unused empty fields",()=>assert.doesNotThrow(()=>validateV2Draft(valid)));
for(const [name,change]of Object.entries({negative:{maximum:"-1"},empty:{maximum:""},exponent:{maximum:"1e3"},hex:{maximum:"0x10"},overflow:{maximum:(1n<<256n).toString()},badTarget:{callTarget:"bad"},zeroAgent:{agent:`0x${"0".repeat(40)}`},oddBytes:{calldata:"0x1"},badRecipient:{recipient:"bad"},zeroChain:{chainId:0},unsafeChain:{chainId:9007199254740993},badSecond:{module:3,secondTarget:"bad"},badSelector:{module:11,secondary:a,selector:"0x01"},badNftId:{module:10,secondary:a,tokenId:"-1"}}))test(`draft rejects ${name}`,()=>assert.throws(()=>validateV2Draft({...valid,...change})));

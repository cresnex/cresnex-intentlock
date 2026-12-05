import { hashCallsV2, hashPolicyV2 } from "./intentV2.mjs";
export function packageCanonicalHashesMatch(value) {
    return hashCallsV2(value.calls) === value.manifest.callsHash
        && hashPolicyV2(value.policy) === value.manifest.policyHash;
}
export function signedPackageSnapshot(value) {
    const firstCall = value.calls[0];
    if (!firstCall)
        throw new Error("Signed package has no calls");
    return {
        agent: value.manifest.agent,
        nonce: value.manifest.nonce,
        callsHash: value.manifest.callsHash,
        policyHash: value.manifest.policyHash,
        callTarget: firstCall.target,
        callValue: firstCall.value,
        calldata: firstCall.data,
        moduleName: value.moduleName,
        recipient: value.policy.assets[0]?.recipient ?? null,
        validAfter: value.manifest.validAfter,
        validUntil: value.manifest.validUntil,
    };
}
export function canUseSignedPackage(value, signatureStale) {
    return value !== null && !signatureStale && packageCanonicalHashesMatch(value);
}

/// @use-src 62:"research/scope-v1_1/ScopeV11PolicyValidator.sol"
object "ScopeV11PolicyValidator_65346" {
    code {
        {
            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
            let _1 := memoryguard(0x80)
            mstore(64, _1)
            if callvalue() { revert(0, 0) }
            let _2 := datasize("ScopeV11PolicyValidator_65346_deployed")
            codecopy(_1, dataoffset("ScopeV11PolicyValidator_65346_deployed"), _2)
            return(_1, _2)
        }
    }
    /// @use-src 62:"research/scope-v1_1/ScopeV11PolicyValidator.sol"
    object "ScopeV11PolicyValidator_65346_deployed" {
        code {
            {
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(64, memoryguard(0xa0))
                if iszero(lt(calldatasize(), 4))
                {
                    switch shr(224, calldataload(0))
                    case 0x4daf586f {
                        if callvalue() { revert(0, 0) }
                        if slt(add(calldatasize(), not(3)), 96) { revert(0, 0) }
                        mstore(0x80, calldataload(4))
                        if gt(mload(0x80), 0xffffffffffffffff) { revert(0, 0) }
                        if iszero(slt(add(mload(0x80), 35), calldatasize())) { revert(0, 0) }
                        if gt(calldataload(add(4, mload(0x80))), 0xffffffffffffffff) { revert(0, 0) }
                        if gt(add(add(mload(0x80), shl(5, calldataload(add(4, mload(0x80))))), 36), calldatasize()) { revert(0, 0) }
                        let offset := calldataload(36)
                        if gt(offset, 0xffffffffffffffff) { revert(0, 0) }
                        let _1 := add(4, offset)
                        if slt(add(sub(calldatasize(), offset), not(3)), 192) { revert(0, 0) }
                        let value := 0
                        value := calldataload(68)
                        let _2 := and(value, sub(shl(160, 1), 1))
                        if iszero(eq(value, _2)) { revert(0, 0) }
                        let value_1 := calldataload(_1)
                        let _3 := iszero(lt(value_1, 12))
                        if _3 { revert(0, 0) }
                        _3 := 0
                        /// @src 62:12750:14791  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) {..."
                        switch /** @src 62:12754:12806  "policy.module == IntentTypesV2.PolicyModule.Transfer" */ iszero(value_1)
                        case /** @src 62:12750:14791  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) {..." */ 0 {
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            _3 := 0
                            _3 := 0
                            /// @src 62:12871:14791  "if (policy.module == IntentTypesV2.PolicyModule.Swap) {..."
                            switch /** @src 62:12875:12923  "policy.module == IntentTypesV2.PolicyModule.Swap" */ eq(value_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                            case /** @src 62:12871:14791  "if (policy.module == IntentTypesV2.PolicyModule.Swap) {..." */ 0 {
                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                _3 := 0
                                _3 := 0
                                /// @src 62:13367:14791  "if (policy.module == IntentTypesV2.PolicyModule.Approval) {..."
                                switch /** @src 62:13371:13423  "policy.module == IntentTypesV2.PolicyModule.Approval" */ eq(value_1, /** @src 62:13388:13423  "IntentTypesV2.PolicyModule.Approval" */ 2)
                                case /** @src 62:13367:14791  "if (policy.module == IntentTypesV2.PolicyModule.Approval) {..." */ 0 {
                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                    _3 := 0
                                    _3 := 0
                                    /// @src 62:13488:14791  "if (policy.module == IntentTypesV2.PolicyModule.Batch) {..."
                                    switch /** @src 62:13492:13541  "policy.module == IntentTypesV2.PolicyModule.Batch" */ eq(value_1, /** @src 62:13509:13541  "IntentTypesV2.PolicyModule.Batch" */ 3)
                                    case /** @src 62:13488:14791  "if (policy.module == IntentTypesV2.PolicyModule.Batch) {..." */ 0 {
                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                        _3 := 0
                                        _3 := 0
                                        /// @src 62:13722:14791  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) {..."
                                        switch /** @src 62:13726:13781  "policy.module == IntentTypesV2.PolicyModule.DeFiDeposit" */ eq(value_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4)
                                        case /** @src 62:13722:14791  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) {..." */ 0 {
                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                            _3 := 0
                                            _3 := 0
                                            /// @src 62:13845:14791  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) {..."
                                            switch /** @src 62:13849:13907  "policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal" */ eq(value_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 5)
                                            case /** @src 62:13845:14791  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) {..." */ 0 {
                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                _3 := 0
                                                _3 := 0
                                                /// @src 62:13983:14791  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..."
                                                switch /** @src 62:13987:14045  "policy.module == IntentTypesV2.PolicyModule.YieldRebalance" */ eq(value_1, /** @src 62:14004:14045  "IntentTypesV2.PolicyModule.YieldRebalance" */ 6)
                                                case /** @src 62:13983:14791  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..." */ 0 {
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    _3 := 0
                                                    _3 := 0
                                                    /// @src 62:14138:14268  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment..."
                                                    let expr := /** @src 62:14138:14197  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment" */ eq(value_1, /** @src 62:14155:14197  "IntentTypesV2.PolicyModule.TreasuryPayment" */ 7)
                                                    /// @src 62:14138:14197  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment"
                                                    let expr_1 := /** @src 62:14138:14268  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment..." */ expr
                                                    if iszero(expr)
                                                    {
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        _3 := 0
                                                        _3 := 0
                                                        /// @src 62:14138:14268  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment..."
                                                        expr := /** @src 62:14217:14268  "policy.module == IntentTypesV2.PolicyModule.Payroll" */ eq(value_1, /** @src 62:14234:14268  "IntentTypesV2.PolicyModule.Payroll" */ 8)
                                                    }
                                                    /// @src 62:14138:14344  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment..."
                                                    let expr_2 := expr
                                                    if iszero(expr)
                                                    {
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        if _3 { revert(0, 0) }
                                                        _3 := 0
                                                        /// @src 62:14138:14344  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment..."
                                                        expr_2 := /** @src 62:14288:14344  "policy.module == IntentTypesV2.PolicyModule.Subscription" */ eq(value_1, /** @src 62:14305:14344  "IntentTypesV2.PolicyModule.Subscription" */ 9)
                                                    }
                                                    /// @src 62:14121:14791  "if (..."
                                                    switch expr_2
                                                    case 0 {
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        if _3 { revert(0, 0) }
                                                        _3 := 0
                                                        /// @src 62:14417:14791  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) {..."
                                                        switch /** @src 62:14421:14476  "policy.module == IntentTypesV2.PolicyModule.NftPurchase" */ eq(value_1, /** @src 62:14438:14476  "IntentTypesV2.PolicyModule.NftPurchase" */ 10)
                                                        case /** @src 62:14417:14791  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) {..." */ 0 {
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            _3 := 0
                                                            _3 := 0
                                                            /// @src 62:14541:14791  "if (policy.module == IntentTypesV2.PolicyModule.Administration) {..."
                                                            switch /** @src 62:14545:14603  "policy.module == IntentTypesV2.PolicyModule.Administration" */ eq(value_1, /** @src 62:14562:14603  "IntentTypesV2.PolicyModule.Administration" */ 11)
                                                            case /** @src 62:14541:14791  "if (policy.module == IntentTypesV2.PolicyModule.Administration) {..." */ 0 {
                                                                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                                                let _4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ shl(224, 0x95e83831))
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                _4 := 0
                                                                mstore(4, /** @src 62:14562:14603  "IntentTypesV2.PolicyModule.Administration" */ 11)
                                                                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:14748:14779  "keccak256(\"unsupported-module\")" */ 0x093b602011ae24fff41e47896c3c8203150a865736adabbc99433fa9a05819b0)
                                                                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                                                revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 68)
                                                            }
                                                            default /// @src 62:14541:14791  "if (policy.module == IntentTypesV2.PolicyModule.Administration) {..."
                                                            {
                                                                /// @src 62:34311:34328  "policy.moduleData"
                                                                let expr_offset, expr_length := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:34311:34328  "policy.moduleData" */ 164))
                                                                /// @src 62:34300:34392  "abi.decode(policy.moduleData, (address, bytes4, uint256, uint256, address, bytes32, uint48))"
                                                                let expr_component, expr_component_1, expr_component_2, expr_component_3, expr_component_4, expr_component_5, expr_component_6 := abi_decode_address_payablet_bytes4t_uint256t_uint256t_address_payablet_bytes32t_uint48(expr_offset, add(expr_offset, expr_length))
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                let _5 := and(/** @src 62:34078:34392  "(..." */ expr_component, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                let _6 := and(/** @src 62:34078:34392  "(..." */ expr_component_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                let _7 := and(/** @src 62:34406:34434  "block.timestamp < validAfter" */ expr_component_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff)
                                                                /// @src 62:34402:34628  "if (block.timestamp < validAfter) {..."
                                                                if /** @src 62:34406:34434  "block.timestamp < validAfter" */ lt(/** @src 62:34406:34421  "block.timestamp" */ timestamp(), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _7)
                                                                /// @src 62:34402:34628  "if (block.timestamp < validAfter) {..."
                                                                {
                                                                    /// @src 62:34563:34602  "abi.encode(block.timestamp, validAfter)"
                                                                    let expr_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                    /// @src 62:34563:34602  "abi.encode(block.timestamp, validAfter)"
                                                                    let _8 := add(expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                    mstore(_8, /** @src 62:34406:34421  "block.timestamp" */ timestamp())
                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                    mstore(add(/** @src 62:34563:34602  "abi.encode(block.timestamp, validAfter)" */ expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), _7)
                                                                    /// @src 62:34563:34602  "abi.encode(block.timestamp, validAfter)"
                                                                    mstore(expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                    /// @src 62:34563:34602  "abi.encode(block.timestamp, validAfter)"
                                                                    finalize_allocation(expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                                    /// @src 62:34553:34603  "keccak256(abi.encode(block.timestamp, validAfter))"
                                                                    fun_violate_31638(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _8, mload(/** @src 62:34553:34603  "keccak256(abi.encode(block.timestamp, validAfter))" */ expr_mpos)))
                                                                }
                                                                /// @src 62:34654:34671  "calls.length != 1"
                                                                let _9 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), 1)
                                                                /// @src 62:34654:34700  "calls.length != 1 || calls[0].target != target"
                                                                let expr_3 := /** @src 62:34654:34671  "calls.length != 1" */ iszero(_9)
                                                                /// @src 62:34654:34700  "calls.length != 1 || calls[0].target != target"
                                                                if _9
                                                                {
                                                                    expr_3 := /** @src 62:34675:34700  "calls[0].target != target" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:34675:34690  "calls[0].target" */ read_from_calldatat_address(/** @src 62:34675:34683  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))), sub(shl(160, 1), 1)), _5))
                                                                }
                                                                /// @src 62:34654:34723  "calls.length != 1 || calls[0].target != target || calls[0].value != 0"
                                                                let expr_4 := expr_3
                                                                if iszero(expr_3)
                                                                {
                                                                    expr_4 := /** @src 62:34704:34723  "calls[0].value != 0" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:34704:34718  "calls[0].value" */ add(/** @src 62:34704:34712  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80)))), 0x20))))
                                                                }
                                                                /// @src 62:34654:34779  "calls.length != 1 || calls[0].target != target || calls[0].value != 0..."
                                                                let expr_5 := expr_4
                                                                if iszero(expr_4)
                                                                {
                                                                    /// @src 62:34753:34761  "calls[0]"
                                                                    let expr_offset_1 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                    /// @src 62:34753:34766  "calls[0].data"
                                                                    let expr_offset_2, expr_length_1 := access_calldata_tail_bytes_calldata(expr_offset_1, add(expr_offset_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:34743:34767  "_selector(calls[0].data)"
                                                                    let var_selector := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                    /// @src 62:41893:41908  "bytes4 selector"
                                                                    var_selector := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    {
                                                                        /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                        var_selector := calldataload(expr_offset_2)
                                                                    }
                                                                    /// @src 62:34654:34779  "calls.length != 1 || calls[0].target != target || calls[0].value != 0..."
                                                                    expr_5 := /** @src 62:34743:34779  "_selector(calls[0].data) != selector" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:34743:34779  "_selector(calls[0].data) != selector" */ var_selector, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), and(/** @src 62:34743:34779  "_selector(calls[0].data) != selector" */ expr_component_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff))))
                                                                }
                                                                /// @src 62:34637:34977  "if (..."
                                                                if expr_5
                                                                {
                                                                    /// @src 62:34909:34951  "abi.encode(calls.length, target, selector)"
                                                                    let expr_mpos_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                    /// @src 62:34909:34951  "abi.encode(calls.length, target, selector)"
                                                                    let _10 := add(expr_mpos_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                    mstore(_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))))
                                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:34909:34951  "abi.encode(calls.length, target, selector)" */ expr_mpos_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), _5)
                                                                    mstore(add(/** @src 62:34909:34951  "abi.encode(calls.length, target, selector)" */ expr_mpos_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96), and(expr_component_1, shl(224, 0xffffffff)))
                                                                    /// @src 62:34909:34951  "abi.encode(calls.length, target, selector)"
                                                                    mstore(expr_mpos_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                                    /// @src 62:34909:34951  "abi.encode(calls.length, target, selector)"
                                                                    finalize_allocation(expr_mpos_1, 128)
                                                                    /// @src 62:34899:34952  "keccak256(abi.encode(calls.length, target, selector))"
                                                                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _10, mload(/** @src 62:34899:34952  "keccak256(abi.encode(calls.length, target, selector))" */ expr_mpos_1)))
                                                                }
                                                                /// @src 62:34991:35025  "selector == SET_PARAMETER_SELECTOR"
                                                                let _11 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:34991:35025  "selector == SET_PARAMETER_SELECTOR" */ expr_component_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff))
                                                                /// @src 62:34991:35068  "selector == SET_PARAMETER_SELECTOR || selector == SET_TREASURY_LIMIT_SELECTOR"
                                                                let expr_6 := /** @src 62:34991:35025  "selector == SET_PARAMETER_SELECTOR" */ eq(_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(225, 0x68c090d3))
                                                                /// @src 62:34991:35068  "selector == SET_PARAMETER_SELECTOR || selector == SET_TREASURY_LIMIT_SELECTOR"
                                                                if iszero(expr_6)
                                                                {
                                                                    expr_6 := /** @src 62:35029:35068  "selector == SET_TREASURY_LIMIT_SELECTOR" */ eq(_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x887e7acf))
                                                                }
                                                                /// @src 62:34987:37399  "if (selector == SET_PARAMETER_SELECTOR || selector == SET_TREASURY_LIMIT_SELECTOR) {..."
                                                                switch expr_6
                                                                case 0 {
                                                                    /// @src 62:35583:37399  "if (selector == SET_APPROVED_ADDRESS_SELECTOR) {..."
                                                                    switch /** @src 62:35587:35628  "selector == SET_APPROVED_ADDRESS_SELECTOR" */ eq(_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x9c5bbc89))
                                                                    case /** @src 62:35583:37399  "if (selector == SET_APPROVED_ADDRESS_SELECTOR) {..." */ 0 {
                                                                        /// @src 62:36132:37399  "if (selector == SET_PAUSED_SELECTOR) {..."
                                                                        switch /** @src 62:36136:36167  "selector == SET_PAUSED_SELECTOR" */ eq(_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(226, 0x05b0e2cf))
                                                                        case /** @src 62:36132:37399  "if (selector == SET_PAUSED_SELECTOR) {..." */ 0 {
                                                                            /// @src 62:36687:37399  "if (selector == GRANT_ROLE_SELECTOR) {..."
                                                                            switch /** @src 62:36691:36722  "selector == GRANT_ROLE_SELECTOR" */ eq(_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x2f2ff15d))
                                                                            case /** @src 62:36687:37399  "if (selector == GRANT_ROLE_SELECTOR) {..." */ 0 {
                                                                                /// @src 62:37366:37386  "abi.encode(selector)"
                                                                                let expr_mpos_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                                /// @src 62:37366:37386  "abi.encode(selector)"
                                                                                let _12 := add(expr_mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                                mstore(_12, _11)
                                                                                /// @src 62:37366:37386  "abi.encode(selector)"
                                                                                mstore(expr_mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                                /// @src 62:37366:37386  "abi.encode(selector)"
                                                                                finalize_allocation(expr_mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                                /// @src 62:37356:37387  "keccak256(abi.encode(selector))"
                                                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _12, mload(/** @src 62:37356:37387  "keccak256(abi.encode(selector))" */ expr_mpos_2)))
                                                                            }
                                                                            default /// @src 62:36687:37399  "if (selector == GRANT_ROLE_SELECTOR) {..."
                                                                            {
                                                                                /// @src 62:36742:36750  "calls[0]"
                                                                                let expr_offset_3 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                                /// @src 62:36742:36755  "calls[0].data"
                                                                                let expr_offset_4, expr_length_2 := access_calldata_tail_bytes_calldata(expr_offset_3, add(expr_offset_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                                /// @src 62:36738:36890  "if (calls[0].data.length != 68) {..."
                                                                                if /** @src 62:36742:36768  "calls[0].data.length != 68" */ iszero(eq(expr_length_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                                                                /// @src 62:36738:36890  "if (calls[0].data.length != 68) {..."
                                                                                {
                                                                                    /// @src 62:36860:36868  "calls[0]"
                                                                                    let expr_offset_5 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                                    /// @src 62:36860:36873  "calls[0].data"
                                                                                    let expr_offset_6, expr_length_3 := access_calldata_tail_bytes_calldata(expr_offset_5, add(expr_offset_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                                    /// @src 62:36850:36874  "keccak256(calls[0].data)"
                                                                                    let _mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:36850:36874  "keccak256(calls[0].data)" */ expr_offset_6, expr_length_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                                    /// @src 62:36850:36874  "keccak256(calls[0].data)"
                                                                                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:36850:36874  "keccak256(calls[0].data)" */ _mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:36850:36874  "keccak256(calls[0].data)" */ _mpos)))
                                                                                }
                                                                                /// @src 62:36954:36962  "calls[0]"
                                                                                let expr_offset_7 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                                /// @src 62:36954:36967  "calls[0].data"
                                                                                let expr_offset_8, expr_length_4 := access_calldata_tail_bytes_calldata(expr_offset_7, add(expr_offset_7, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                                /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                                if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_4)
                                                                                {
                                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                                    revert(0, 0)
                                                                                }
                                                                                /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                                if slt(add(sub(/** @src 62:36943:36992  "abi.decode(calls[0].data[4:], (bytes32, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_8, expr_length_4), expr_offset_8), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ not(3)), 64)
                                                                                /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                                {
                                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                                    revert(0, 0)
                                                                                }
                                                                                let value_2 := calldataload(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                                let _13 := and(abi_decode_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36)), sub(shl(160, 1), 1))
                                                                                /// @src 62:37010:37028  "actualRole != role"
                                                                                let _14 := eq(value_2, expr_component_5)
                                                                                /// @src 62:37010:37058  "actualRole != role || grantee != approvedAddress"
                                                                                let expr_7 := /** @src 62:37010:37028  "actualRole != role" */ iszero(_14)
                                                                                /// @src 62:37010:37058  "actualRole != role || grantee != approvedAddress"
                                                                                if _14
                                                                                {
                                                                                    expr_7 := /** @src 62:37032:37058  "grantee != approvedAddress" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _13, _6))
                                                                                }
                                                                                /// @src 62:37006:37264  "if (actualRole != role || grantee != approvedAddress) {..."
                                                                                if expr_7
                                                                                {
                                                                                    /// @src 62:37199:37230  "abi.encode(actualRole, grantee)"
                                                                                    let expr_mpos_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                                    /// @src 62:37199:37230  "abi.encode(actualRole, grantee)"
                                                                                    let _15 := add(expr_mpos_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                                    mstore(_15, value_2)
                                                                                    mstore(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(/** @src 62:37199:37230  "abi.encode(actualRole, grantee)" */ expr_mpos_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), _13)
                                                                                    /// @src 62:37199:37230  "abi.encode(actualRole, grantee)"
                                                                                    mstore(expr_mpos_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                                    /// @src 62:37199:37230  "abi.encode(actualRole, grantee)"
                                                                                    finalize_allocation(expr_mpos_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                                                    /// @src 62:37189:37231  "keccak256(abi.encode(actualRole, grantee))"
                                                                                    fun_violate_31638(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _15, mload(/** @src 62:37189:37231  "keccak256(abi.encode(actualRole, grantee))" */ expr_mpos_3)))
                                                                                }
                                                                            }
                                                                        }
                                                                        default /// @src 62:36132:37399  "if (selector == SET_PAUSED_SELECTOR) {..."
                                                                        {
                                                                            /// @src 62:36187:36195  "calls[0]"
                                                                            let expr_offset_9 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                            /// @src 62:36187:36200  "calls[0].data"
                                                                            let expr_offset_10, expr_length_5 := access_calldata_tail_bytes_calldata(expr_offset_9, add(expr_offset_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                            /// @src 62:36183:36335  "if (calls[0].data.length != 36) {..."
                                                                            if /** @src 62:36187:36213  "calls[0].data.length != 36" */ iszero(eq(expr_length_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36))
                                                                            /// @src 62:36183:36335  "if (calls[0].data.length != 36) {..."
                                                                            {
                                                                                /// @src 62:36305:36313  "calls[0]"
                                                                                let expr_offset_11 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                                /// @src 62:36305:36318  "calls[0].data"
                                                                                let expr_offset_12, expr_length_6 := access_calldata_tail_bytes_calldata(expr_offset_11, add(expr_offset_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                                /// @src 62:36295:36319  "keccak256(calls[0].data)"
                                                                                let _mpos_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:36295:36319  "keccak256(calls[0].data)" */ expr_offset_12, expr_length_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                                /// @src 62:36295:36319  "keccak256(calls[0].data)"
                                                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:36295:36319  "keccak256(calls[0].data)" */ _mpos_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:36295:36319  "keccak256(calls[0].data)" */ _mpos_1)))
                                                                            }
                                                                            /// @src 62:36375:36383  "calls[0]"
                                                                            let expr_offset_13 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                            /// @src 62:36375:36388  "calls[0].data"
                                                                            let expr_offset_14, expr_length_7 := access_calldata_tail_bytes_calldata(expr_offset_13, add(expr_offset_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                            if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_7)
                                                                            {
                                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                                revert(0, 0)
                                                                            }
                                                                            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                            if slt(add(sub(/** @src 62:36364:36401  "abi.decode(calls[0].data[4:], (bool))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_14, expr_length_7), expr_offset_14), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ not(3)), 0x20)
                                                                            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                            {
                                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                                revert(0, 0)
                                                                            }
                                                                            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                            let value0 := /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ abi_decode_bool(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_14, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                            /// @src 62:36364:36409  "abi.decode(calls[0].data[4:], (bool)) ? 1 : 0"
                                                                            let expr_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                            /// @src 62:36364:36409  "abi.decode(calls[0].data[4:], (bool)) ? 1 : 0"
                                                                            switch value0
                                                                            case 0 {
                                                                                expr_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                            }
                                                                            default /// @src 62:36364:36409  "abi.decode(calls[0].data[4:], (bool)) ? 1 : 0"
                                                                            {
                                                                                expr_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                                                                            }
                                                                            /// @src 62:36348:36409  "uint256 value = abi.decode(calls[0].data[4:], (bool)) ? 1 : 0"
                                                                            let var_value := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:36348:36409  "uint256 value = abi.decode(calls[0].data[4:], (bool)) ? 1 : 0" */ expr_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xff)
                                                                            /// @src 62:36427:36461  "value < minimum || value > maximum"
                                                                            let expr_9 := /** @src 62:36427:36442  "value < minimum" */ lt(var_value, expr_component_2)
                                                                            /// @src 62:36427:36461  "value < minimum || value > maximum"
                                                                            if iszero(expr_9)
                                                                            {
                                                                                expr_9 := /** @src 62:36446:36461  "value > maximum" */ gt(var_value, expr_component_3)
                                                                            }
                                                                            /// @src 62:36423:36671  "if (value < minimum || value > maximum) {..."
                                                                            if expr_9
                                                                            {
                                                                                /// @src 62:36602:36637  "abi.encode(value, minimum, maximum)"
                                                                                let expr_mpos_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                                /// @src 62:36602:36637  "abi.encode(value, minimum, maximum)"
                                                                                let _16 := add(expr_mpos_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                                /// @src 62:36602:36637  "abi.encode(value, minimum, maximum)"
                                                                                let _17 := sub(abi_encode_uint256_uint256_uint256(_16, var_value, expr_component_2, expr_component_3), expr_mpos_4)
                                                                                mstore(expr_mpos_4, add(_17, not(31)))
                                                                                finalize_allocation(expr_mpos_4, _17)
                                                                                /// @src 62:36592:36638  "keccak256(abi.encode(value, minimum, maximum))"
                                                                                fun_violate_31638(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _16, mload(/** @src 62:36592:36638  "keccak256(abi.encode(value, minimum, maximum))" */ expr_mpos_4)))
                                                                            }
                                                                        }
                                                                    }
                                                                    default /// @src 62:35583:37399  "if (selector == SET_APPROVED_ADDRESS_SELECTOR) {..."
                                                                    {
                                                                        /// @src 62:35648:35656  "calls[0]"
                                                                        let expr_offset_15 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                        /// @src 62:35648:35661  "calls[0].data"
                                                                        let expr_offset_16, expr_length_8 := access_calldata_tail_bytes_calldata(expr_offset_15, add(expr_offset_15, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:35644:35796  "if (calls[0].data.length != 36) {..."
                                                                        if /** @src 62:35648:35674  "calls[0].data.length != 36" */ iszero(eq(expr_length_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36))
                                                                        /// @src 62:35644:35796  "if (calls[0].data.length != 36) {..."
                                                                        {
                                                                            /// @src 62:35766:35774  "calls[0]"
                                                                            let expr_offset_17 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                            /// @src 62:35766:35779  "calls[0].data"
                                                                            let expr_offset_18, expr_length_9 := access_calldata_tail_bytes_calldata(expr_offset_17, add(expr_offset_17, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                            /// @src 62:35756:35780  "keccak256(calls[0].data)"
                                                                            let _mpos_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:35756:35780  "keccak256(calls[0].data)" */ expr_offset_18, expr_length_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                            /// @src 62:35756:35780  "keccak256(calls[0].data)"
                                                                            fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:35756:35780  "keccak256(calls[0].data)" */ _mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:35756:35780  "keccak256(calls[0].data)" */ _mpos_2)))
                                                                        }
                                                                        /// @src 62:35836:35844  "calls[0]"
                                                                        let expr_offset_19 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                        /// @src 62:35836:35849  "calls[0].data"
                                                                        let expr_offset_20, expr_length_10 := access_calldata_tail_bytes_calldata(expr_offset_19, add(expr_offset_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                        if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_10)
                                                                        {
                                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                            revert(0, 0)
                                                                        }
                                                                        /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                        if slt(add(sub(/** @src 62:35825:35865  "abi.decode(calls[0].data[4:], (address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_20, expr_length_10), expr_offset_20), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ not(3)), 0x20)
                                                                        /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                        {
                                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                            revert(0, 0)
                                                                        }
                                                                        let _18 := and(abi_decode_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_20, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4)), sub(shl(160, 1), 1))
                                                                        /// @src 62:35879:36116  "if (value != approvedAddress) {..."
                                                                        if /** @src 62:35883:35907  "value != approvedAddress" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _18, _6))
                                                                        /// @src 62:35879:36116  "if (value != approvedAddress) {..."
                                                                        {
                                                                            /// @src 62:36048:36082  "abi.encode(value, approvedAddress)"
                                                                            let expr_mpos_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                            /// @src 62:36048:36082  "abi.encode(value, approvedAddress)"
                                                                            let _19 := add(expr_mpos_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                            /// @src 62:36048:36082  "abi.encode(value, approvedAddress)"
                                                                            let _20 := sub(abi_encode_address_address(_19, _18, _6), expr_mpos_5)
                                                                            mstore(expr_mpos_5, add(_20, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                                            /// @src 62:36048:36082  "abi.encode(value, approvedAddress)"
                                                                            finalize_allocation(expr_mpos_5, _20)
                                                                            /// @src 62:36038:36083  "keccak256(abi.encode(value, approvedAddress))"
                                                                            fun_violate_31638(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _19, mload(/** @src 62:36038:36083  "keccak256(abi.encode(value, approvedAddress))" */ expr_mpos_5)))
                                                                        }
                                                                    }
                                                                }
                                                                default /// @src 62:34987:37399  "if (selector == SET_PARAMETER_SELECTOR || selector == SET_TREASURY_LIMIT_SELECTOR) {..."
                                                                {
                                                                    /// @src 62:35088:35096  "calls[0]"
                                                                    let expr_offset_21 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                    /// @src 62:35088:35101  "calls[0].data"
                                                                    let expr_offset_22, expr_length_11 := access_calldata_tail_bytes_calldata(expr_offset_21, add(expr_offset_21, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:35084:35236  "if (calls[0].data.length != 36) {..."
                                                                    if /** @src 62:35088:35114  "calls[0].data.length != 36" */ iszero(eq(expr_length_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36))
                                                                    /// @src 62:35084:35236  "if (calls[0].data.length != 36) {..."
                                                                    {
                                                                        /// @src 62:35206:35214  "calls[0]"
                                                                        let expr_offset_23 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                        /// @src 62:35206:35219  "calls[0].data"
                                                                        let expr_offset_24, expr_length_12 := access_calldata_tail_bytes_calldata(expr_offset_23, add(expr_offset_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:35196:35220  "keccak256(calls[0].data)"
                                                                        let _mpos_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:35196:35220  "keccak256(calls[0].data)" */ expr_offset_24, expr_length_12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                        /// @src 62:35196:35220  "keccak256(calls[0].data)"
                                                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:35196:35220  "keccak256(calls[0].data)" */ _mpos_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:35196:35220  "keccak256(calls[0].data)" */ _mpos_3)))
                                                                    }
                                                                    /// @src 62:35276:35284  "calls[0]"
                                                                    let expr_offset_25 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                                    /// @src 62:35276:35289  "calls[0].data"
                                                                    let expr_offset_26, expr_length_13 := access_calldata_tail_bytes_calldata(expr_offset_25, add(expr_offset_25, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                    if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_13)
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                    if slt(add(sub(/** @src 62:35265:35305  "abi.decode(calls[0].data[4:], (uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_26, expr_length_13), expr_offset_26), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ not(3)), 0x20)
                                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    let value_3 := calldataload(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_26, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                    /// @src 62:35323:35357  "value < minimum || value > maximum"
                                                                    let expr_10 := /** @src 62:35323:35338  "value < minimum" */ lt(value_3, expr_component_2)
                                                                    /// @src 62:35323:35357  "value < minimum || value > maximum"
                                                                    if iszero(expr_10)
                                                                    {
                                                                        expr_10 := /** @src 62:35342:35357  "value > maximum" */ gt(value_3, expr_component_3)
                                                                    }
                                                                    /// @src 62:35319:35567  "if (value < minimum || value > maximum) {..."
                                                                    if expr_10
                                                                    {
                                                                        /// @src 62:35498:35533  "abi.encode(value, minimum, maximum)"
                                                                        let expr_mpos_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                        /// @src 62:35498:35533  "abi.encode(value, minimum, maximum)"
                                                                        let _21 := add(expr_mpos_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                        /// @src 62:35498:35533  "abi.encode(value, minimum, maximum)"
                                                                        let _22 := sub(abi_encode_uint256_uint256_uint256(_21, value_3, expr_component_2, expr_component_3), expr_mpos_6)
                                                                        mstore(expr_mpos_6, add(_22, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                                        /// @src 62:35498:35533  "abi.encode(value, minimum, maximum)"
                                                                        finalize_allocation(expr_mpos_6, _22)
                                                                        /// @src 62:35488:35534  "keccak256(abi.encode(value, minimum, maximum))"
                                                                        fun_violate_31638(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _21, mload(/** @src 62:35488:35534  "keccak256(abi.encode(value, minimum, maximum))" */ expr_mpos_6)))
                                                                    }
                                                                }
                                                            }
                                                        }
                                                        default /// @src 62:14417:14791  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) {..."
                                                        {
                                                            /// @src 62:28469:28486  "policy.moduleData"
                                                            let expr_offset_27, expr_length_14 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:28469:28486  "policy.moduleData" */ 164))
                                                            /// @src 62:28445:28613  "abi.decode(..."
                                                            let expr_component_7, expr_component_8, expr_component_9, expr_component_10, expr_component_11, expr_component_12, expr_component_13, expr_component_14, expr_component_15, expr_component_16, expr_component_17, expr_component_18 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_address_payablet_uint256t_address_payablet_uint256t_uint8t_address_payablet_uint256t_bool(expr_offset_27, add(expr_offset_27, expr_length_14))
                                                            /// @src 62:28623:28644  "uint256 purchaseCount"
                                                            let var_purchaseCount := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:28623:28644  "uint256 purchaseCount"
                                                            var_purchaseCount := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:28659:28668  "uint256 i"
                                                            let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:28659:28668  "uint256 i"
                                                            var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:28654:32032  "for (uint256 i; i < calls.length; ++i) {..."
                                                            for { }
                                                            /** @src 62:28670:28686  "i < calls.length" */ lt(var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))))
                                                            /// @src 62:28659:28668  "uint256 i"
                                                            {
                                                                /// @src 62:28688:28691  "++i"
                                                                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:28688:28691  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                                                            }
                                                            /// @src 62:28688:28691  "++i"
                                                            {
                                                                /// @src 62:28711:28772  "paymentToken != address(0) && calls[i].target == paymentToken"
                                                                let expr_11 := /** @src 62:28711:28737  "paymentToken != address(0)" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                                                                /// @src 62:28711:28772  "paymentToken != address(0) && calls[i].target == paymentToken"
                                                                if /** @src 62:28711:28737  "paymentToken != address(0)" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                                                                /// @src 62:28711:28772  "paymentToken != address(0) && calls[i].target == paymentToken"
                                                                {
                                                                    expr_11 := /** @src 62:28741:28772  "calls[i].target == paymentToken" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28741:28756  "calls[i].target" */ read_from_calldatat_address(/** @src 62:28741:28749  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:28741:28749  "calls[i]" */ var_i)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                }
                                                                /// @src 62:28707:29436  "if (paymentToken != address(0) && calls[i].target == paymentToken) {..."
                                                                if expr_11
                                                                {
                                                                    /// @src 62:28796:28804  "calls[i]"
                                                                    let expr_offset_28 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:28796:28804  "calls[i]" */ var_i)
                                                                    /// @src 62:28796:28809  "calls[i].data"
                                                                    let expr_offset_29, expr_length_15 := access_calldata_tail_bytes_calldata(expr_offset_28, add(expr_offset_28, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:28796:28822  "calls[i].data.length != 68"
                                                                    let _23 := eq(expr_length_15, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
                                                                    /// @src 62:28796:28870  "calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                                    let expr_12 := /** @src 62:28796:28822  "calls[i].data.length != 68" */ iszero(_23)
                                                                    /// @src 62:28796:28870  "calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                                    if _23
                                                                    {
                                                                        /// @src 62:28836:28844  "calls[i]"
                                                                        let expr_offset_30 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:28836:28844  "calls[i]" */ var_i)
                                                                        /// @src 62:28836:28849  "calls[i].data"
                                                                        let expr_offset_31, expr_length_16 := access_calldata_tail_bytes_calldata(expr_offset_30, add(expr_offset_30, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:28826:28850  "_selector(calls[i].data)"
                                                                        let var_selector_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                        /// @src 62:41893:41908  "bytes4 selector"
                                                                        var_selector_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                        /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                        if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_16, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                        /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                        {
                                                                            /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                            var_selector_1 := calldataload(expr_offset_31)
                                                                        }
                                                                        /// @src 62:28796:28870  "calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                                        expr_12 := /** @src 62:28826:28870  "_selector(calls[i].data) != APPROVE_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28826:28870  "_selector(calls[i].data) != APPROVE_SELECTOR" */ var_selector_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:782:805  "IERC20.approve.selector" */ shl(224, 0x095ea7b3)))
                                                                    }
                                                                    /// @src 62:28792:29000  "if (calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR) {..."
                                                                    if expr_12
                                                                    {
                                                                        /// @src 62:28966:28974  "calls[i]"
                                                                        let expr_offset_32 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:28966:28974  "calls[i]" */ var_i)
                                                                        /// @src 62:28966:28979  "calls[i].data"
                                                                        let expr_offset_33, expr_length_17 := access_calldata_tail_bytes_calldata(expr_offset_32, add(expr_offset_32, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:28956:28980  "keccak256(calls[i].data)"
                                                                        let _mpos_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:28956:28980  "keccak256(calls[i].data)" */ expr_offset_33, expr_length_17, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                        /// @src 62:28956:28980  "keccak256(calls[i].data)"
                                                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:28956:28980  "keccak256(calls[i].data)" */ _mpos_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:28956:28980  "keccak256(calls[i].data)" */ _mpos_4)))
                                                                    }
                                                                    /// @src 62:29064:29072  "calls[i]"
                                                                    let expr_offset_34 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:29064:29072  "calls[i]" */ var_i)
                                                                    /// @src 62:29064:29077  "calls[i].data"
                                                                    let expr_offset_35, expr_length_18 := access_calldata_tail_bytes_calldata(expr_offset_34, add(expr_offset_34, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                    if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_18)
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    /// @src 62:29053:29102  "abi.decode(calls[i].data[4:], (address, uint256))"
                                                                    let expr_component_19, expr_component_20 := abi_decode_address_payablet_uint256(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_35, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:29053:29102  "abi.decode(calls[i].data[4:], (address, uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_35, expr_length_18))
                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                    let _24 := and(/** @src 62:29017:29102  "(address spender, uint256 amount) = abi.decode(calls[i].data[4:], (address, uint256))" */ expr_component_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                    /// @src 62:29124:29146  "spender != marketplace"
                                                                    let _25 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _24, and(/** @src 62:28105:28613  "(..." */ expr_component_7, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                    /// @src 62:29124:29169  "spender != marketplace || amount > maxPayment"
                                                                    let expr_13 := /** @src 62:29124:29146  "spender != marketplace" */ iszero(_25)
                                                                    /// @src 62:29124:29169  "spender != marketplace || amount > maxPayment"
                                                                    if _25
                                                                    {
                                                                        expr_13 := /** @src 62:29150:29169  "amount > maxPayment" */ gt(expr_component_20, expr_component_12)
                                                                    }
                                                                    /// @src 62:29120:29396  "if (spender != marketplace || amount > maxPayment) {..."
                                                                    if expr_13
                                                                    {
                                                                        /// @src 62:29315:29354  "abi.encode(spender, amount, maxPayment)"
                                                                        let expr_mpos_7 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                        /// @src 62:29315:29354  "abi.encode(spender, amount, maxPayment)"
                                                                        let _26 := add(expr_mpos_7, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                        /// @src 62:29315:29354  "abi.encode(spender, amount, maxPayment)"
                                                                        let _27 := sub(abi_encode_address_uint256_uint256(_26, _24, expr_component_20, expr_component_12), expr_mpos_7)
                                                                        mstore(expr_mpos_7, add(_27, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                                        /// @src 62:29315:29354  "abi.encode(spender, amount, maxPayment)"
                                                                        finalize_allocation(expr_mpos_7, _27)
                                                                        /// @src 62:29305:29355  "keccak256(abi.encode(spender, amount, maxPayment))"
                                                                        fun_violate_31665(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _26, mload(/** @src 62:29305:29355  "keccak256(abi.encode(spender, amount, maxPayment))" */ expr_mpos_7)))
                                                                    }
                                                                    /// @src 62:29413:29421  "continue"
                                                                    continue
                                                                }
                                                                /// @src 62:29449:29622  "if (calls[i].target != marketplace) {..."
                                                                if /** @src 62:29453:29483  "calls[i].target != marketplace" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:29453:29468  "calls[i].target" */ read_from_calldatat_address(/** @src 62:29453:29461  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:29453:29461  "calls[i]" */ var_i)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:28105:28613  "(..." */ expr_component_7, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                                                                /// @src 62:29449:29622  "if (calls[i].target != marketplace) {..."
                                                                {
                                                                    /// @src 62:29589:29604  "calls[i].target"
                                                                    let expr_14 := read_from_calldatat_address(/** @src 62:29589:29597  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:29589:29597  "calls[i]" */ var_i))
                                                                    /// @src 62:29575:29605  "abi.encode(i, calls[i].target)"
                                                                    let expr_mpos_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                    /// @src 62:29575:29605  "abi.encode(i, calls[i].target)"
                                                                    let _28 := add(expr_mpos_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                    /// @src 62:29575:29605  "abi.encode(i, calls[i].target)"
                                                                    let _29 := sub(abi_encode_uint256_address(_28, var_i, expr_14), expr_mpos_8)
                                                                    mstore(expr_mpos_8, add(_29, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                                    /// @src 62:29575:29605  "abi.encode(i, calls[i].target)"
                                                                    finalize_allocation(expr_mpos_8, _29)
                                                                    /// @src 62:29565:29606  "keccak256(abi.encode(i, calls[i].target))"
                                                                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _28, mload(/** @src 62:29565:29606  "keccak256(abi.encode(i, calls[i].target))" */ expr_mpos_8)))
                                                                }
                                                                /// @src 62:29635:31993  "if (standard == 1) {..."
                                                                switch /** @src 62:29639:29652  "standard == 1" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:29639:29652  "standard == 1" */ expr_component_15, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xff), 1)
                                                                case /** @src 62:29635:31993  "if (standard == 1) {..." */ 0 {
                                                                    /// @src 62:30667:30675  "calls[i]"
                                                                    let expr_offset_36 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:30667:30675  "calls[i]" */ var_i)
                                                                    /// @src 62:30667:30680  "calls[i].data"
                                                                    let expr_offset_37, expr_length_19 := access_calldata_tail_bytes_calldata(expr_offset_36, add(expr_offset_36, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:30657:30681  "_selector(calls[i].data)"
                                                                    let var_selector_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                    /// @src 62:41893:41908  "bytes4 selector"
                                                                    var_selector_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    {
                                                                        /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                        var_selector_2 := calldataload(expr_offset_37)
                                                                    }
                                                                    /// @src 62:30657:30702  "_selector(calls[i].data) != BUY_1155_SELECTOR"
                                                                    let _30 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:30657:30702  "_selector(calls[i].data) != BUY_1155_SELECTOR" */ var_selector_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), shl(224, 0xc816382b))
                                                                    /// @src 62:30657:30733  "_selector(calls[i].data) != BUY_1155_SELECTOR || calls[i].data.length != 196"
                                                                    let expr_15 := /** @src 62:30657:30702  "_selector(calls[i].data) != BUY_1155_SELECTOR" */ iszero(_30)
                                                                    /// @src 62:30657:30733  "_selector(calls[i].data) != BUY_1155_SELECTOR || calls[i].data.length != 196"
                                                                    if _30
                                                                    {
                                                                        /// @src 62:30706:30714  "calls[i]"
                                                                        let expr_offset_38 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:30706:30714  "calls[i]" */ var_i)
                                                                        /// @src 62:30706:30719  "calls[i].data"
                                                                        let expr_offset_39, expr_length_20 := access_calldata_tail_bytes_calldata(expr_offset_38, add(expr_offset_38, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:30657:30733  "_selector(calls[i].data) != BUY_1155_SELECTOR || calls[i].data.length != 196"
                                                                        expr_15 := /** @src 62:30706:30733  "calls[i].data.length != 196" */ iszero(eq(expr_length_20, /** @src 62:30730:30733  "196" */ 0xc4))
                                                                    }
                                                                    /// @src 62:30653:30863  "if (_selector(calls[i].data) != BUY_1155_SELECTOR || calls[i].data.length != 196) {..."
                                                                    if expr_15
                                                                    {
                                                                        /// @src 62:30829:30837  "calls[i]"
                                                                        let expr_offset_40 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:30829:30837  "calls[i]" */ var_i)
                                                                        /// @src 62:30829:30842  "calls[i].data"
                                                                        let expr_offset_41, expr_length_21 := access_calldata_tail_bytes_calldata(expr_offset_40, add(expr_offset_40, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:30819:30843  "keccak256(calls[i].data)"
                                                                        let _mpos_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:30819:30843  "keccak256(calls[i].data)" */ expr_offset_41, expr_length_21, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                        /// @src 62:30819:30843  "keccak256(calls[i].data)"
                                                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:30819:30843  "keccak256(calls[i].data)" */ _mpos_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:30819:30843  "keccak256(calls[i].data)" */ _mpos_5)))
                                                                    }
                                                                    /// @src 62:31145:31153  "calls[i]"
                                                                    let expr_offset_42 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:31145:31153  "calls[i]" */ var_i)
                                                                    /// @src 62:31145:31158  "calls[i].data"
                                                                    let expr_offset_43, expr_length_22 := access_calldata_tail_bytes_calldata(expr_offset_42, add(expr_offset_42, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                    if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_22)
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    /// @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))"
                                                                    if slt(add(sub(/** @src 62:31134:31219  "abi.decode(calls[i].data[4:], (address, uint256, uint256, address, uint256, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, expr_length_22), expr_offset_43), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ not(3)), 192)
                                                                    /// @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))"
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    /// @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))"
                                                                    let value0_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_43, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                    /// @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))"
                                                                    let value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, /** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ 100))
                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                    let value_4 := calldataload(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, /** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ 132))
                                                                    /// @src 62:31630:31647  "requireExactToken"
                                                                    fun_validateNftArguments(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:30880:31219  "(..." */ value0_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), calldataload(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36)), and(/** @src 62:30880:31219  "(..." */ value3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:31630:31647  "requireExactToken" */ value_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(abi_decode_address_payable(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, /** @src 62:28469:28486  "policy.moduleData" */ 164)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:28105:28613  "(..." */ expr_component_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:31630:31647  "requireExactToken" */ expr_component_9, expr_component_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:31630:31647  "requireExactToken" */ expr_component_12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28105:28613  "(..." */ expr_component_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:31630:31647  "requireExactToken" */ expr_component_18)
                                                                    /// @src 62:31735:31740  "price"
                                                                    fun_validatePaymentValue(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:31705:31719  "calls[i].value" */ add(/** @src 62:31705:31713  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:31705:31713  "calls[i]" */ var_i), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)), and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:31735:31740  "price" */ value_4)
                                                                    /// @src 62:31759:31979  "if (quantity < minQuantity) {..."
                                                                    if /** @src 62:31763:31785  "quantity < minQuantity" */ lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)), /** @src 62:31763:31785  "quantity < minQuantity" */ expr_component_14)
                                                                    /// @src 62:31759:31979  "if (quantity < minQuantity) {..."
                                                                    {
                                                                        /// @src 62:31904:31937  "abi.encode(quantity, minQuantity)"
                                                                        let expr_mpos_9 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                        /// @src 62:31904:31937  "abi.encode(quantity, minQuantity)"
                                                                        let _31 := add(expr_mpos_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                        mstore(_31, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_43, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)))
                                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                        mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:31904:31937  "abi.encode(quantity, minQuantity)" */ expr_mpos_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_14)
                                                                        /// @src 62:31904:31937  "abi.encode(quantity, minQuantity)"
                                                                        mstore(expr_mpos_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                        /// @src 62:31904:31937  "abi.encode(quantity, minQuantity)"
                                                                        finalize_allocation(expr_mpos_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                                        /// @src 62:31894:31938  "keccak256(abi.encode(quantity, minQuantity))"
                                                                        fun_violate_31668(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _31, mload(/** @src 62:31894:31938  "keccak256(abi.encode(quantity, minQuantity))" */ expr_mpos_9)))
                                                                    }
                                                                }
                                                                default /// @src 62:29635:31993  "if (standard == 1) {..."
                                                                {
                                                                    /// @src 62:29686:29694  "calls[i]"
                                                                    let expr_offset_44 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:29686:29694  "calls[i]" */ var_i)
                                                                    /// @src 62:29686:29699  "calls[i].data"
                                                                    let expr_offset_45, expr_length_23 := access_calldata_tail_bytes_calldata(expr_offset_44, add(expr_offset_44, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:29676:29700  "_selector(calls[i].data)"
                                                                    let var_selector_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                    /// @src 62:41893:41908  "bytes4 selector"
                                                                    var_selector_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    {
                                                                        /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                        var_selector_3 := calldataload(expr_offset_45)
                                                                    }
                                                                    /// @src 62:29676:29720  "_selector(calls[i].data) != BUY_721_SELECTOR"
                                                                    let _32 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:29676:29720  "_selector(calls[i].data) != BUY_721_SELECTOR" */ var_selector_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), shl(224, 0x04c53489))
                                                                    /// @src 62:29676:29751  "_selector(calls[i].data) != BUY_721_SELECTOR || calls[i].data.length != 164"
                                                                    let expr_16 := /** @src 62:29676:29720  "_selector(calls[i].data) != BUY_721_SELECTOR" */ iszero(_32)
                                                                    /// @src 62:29676:29751  "_selector(calls[i].data) != BUY_721_SELECTOR || calls[i].data.length != 164"
                                                                    if _32
                                                                    {
                                                                        /// @src 62:29724:29732  "calls[i]"
                                                                        let expr_offset_46 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:29724:29732  "calls[i]" */ var_i)
                                                                        /// @src 62:29724:29737  "calls[i].data"
                                                                        let expr_offset_47, expr_length_24 := access_calldata_tail_bytes_calldata(expr_offset_46, add(expr_offset_46, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:29676:29751  "_selector(calls[i].data) != BUY_721_SELECTOR || calls[i].data.length != 164"
                                                                        expr_16 := /** @src 62:29724:29751  "calls[i].data.length != 164" */ iszero(eq(expr_length_24, /** @src 62:28469:28486  "policy.moduleData" */ 164))
                                                                    }
                                                                    /// @src 62:29672:29881  "if (_selector(calls[i].data) != BUY_721_SELECTOR || calls[i].data.length != 164) {..."
                                                                    if expr_16
                                                                    {
                                                                        /// @src 62:29847:29855  "calls[i]"
                                                                        let expr_offset_48 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:29847:29855  "calls[i]" */ var_i)
                                                                        /// @src 62:29847:29860  "calls[i].data"
                                                                        let expr_offset_49, expr_length_25 := access_calldata_tail_bytes_calldata(expr_offset_48, add(expr_offset_48, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                        /// @src 62:29837:29861  "keccak256(calls[i].data)"
                                                                        let _mpos_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:29837:29861  "keccak256(calls[i].data)" */ expr_offset_49, expr_length_25, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                        /// @src 62:29837:29861  "keccak256(calls[i].data)"
                                                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:29837:29861  "keccak256(calls[i].data)" */ _mpos_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:29837:29861  "keccak256(calls[i].data)" */ _mpos_6)))
                                                                    }
                                                                    /// @src 62:30027:30035  "calls[i]"
                                                                    let expr_offset_50 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:30027:30035  "calls[i]" */ var_i)
                                                                    /// @src 62:30027:30040  "calls[i].data"
                                                                    let expr_offset_51, expr_length_26 := access_calldata_tail_bytes_calldata(expr_offset_50, add(expr_offset_50, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                    if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_26)
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                                                                    if slt(add(sub(/** @src 62:30016:30092  "abi.decode(calls[i].data[4:], (address, uint256, address, uint256, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_51, expr_length_26), expr_offset_51), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ not(3)), /** @src 62:28469:28486  "policy.moduleData" */ 160)
                                                                    /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                                                                    {
                                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                        revert(0, 0)
                                                                    }
                                                                    /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                                                                    let value0_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_51, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                    /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                                                                    let value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_51, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                                                    let value_5 := calldataload(/** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_51, /** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ 100))
                                                                    /// @src 62:30503:30520  "requireExactToken"
                                                                    fun_validateNftArguments(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:29898:30092  "(address actualCollection, uint256 actualId, address payToken, uint256 price, address receiver) =..." */ value0_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), calldataload(/** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_51, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36)), and(/** @src 62:29898:30092  "(address actualCollection, uint256 actualId, address payToken, uint256 price, address receiver) =..." */ value2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:30503:30520  "requireExactToken" */ value_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(abi_decode_address_payable(/** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_51, /** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ 132)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:28105:28613  "(..." */ expr_component_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:30503:30520  "requireExactToken" */ expr_component_9, expr_component_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:30503:30520  "requireExactToken" */ expr_component_12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:28105:28613  "(..." */ expr_component_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:30503:30520  "requireExactToken" */ expr_component_18)
                                                                    /// @src 62:30608:30613  "price"
                                                                    fun_validatePaymentValue(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:30578:30592  "calls[i].value" */ add(/** @src 62:30578:30586  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:30578:30586  "calls[i]" */ var_i), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)), and(/** @src 62:28105:28613  "(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:30608:30613  "price" */ value_5)
                                                                }
                                                                /// @src 62:32006:32021  "++purchaseCount"
                                                                var_purchaseCount := increment_uint256(var_purchaseCount)
                                                            }
                                                            /// @src 62:32041:32189  "if (purchaseCount != 1) {..."
                                                            if /** @src 62:32045:32063  "purchaseCount != 1" */ iszero(eq(var_purchaseCount, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1))
                                                            /// @src 62:32041:32189  "if (purchaseCount != 1) {..."
                                                            {
                                                                /// @src 62:32151:32176  "abi.encode(purchaseCount)"
                                                                let expr_mpos_10 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                /// @src 62:32151:32176  "abi.encode(purchaseCount)"
                                                                let _33 := add(expr_mpos_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                mstore(_33, var_purchaseCount)
                                                                /// @src 62:32151:32176  "abi.encode(purchaseCount)"
                                                                mstore(expr_mpos_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                /// @src 62:32151:32176  "abi.encode(purchaseCount)"
                                                                finalize_allocation(expr_mpos_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                /// @src 62:32141:32177  "keccak256(abi.encode(purchaseCount))"
                                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _33, mload(/** @src 62:32141:32177  "keccak256(abi.encode(purchaseCount))" */ expr_mpos_10)))
                                                            }
                                                        }
                                                    }
                                                    default /// @src 62:14121:14791  "if (..."
                                                    {
                                                        /// @src 62:19447:19460  "address asset"
                                                        let var_asset := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                        /// @src 62:19470:19487  "address recipient"
                                                        let var_recipient := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                        /// @src 62:19497:19512  "uint256 maximum"
                                                        let var_maximum := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                        if _3 { revert(0, 0) }
                                                        _3 := 0
                                                        /// @src 62:19522:20167  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) {..."
                                                        switch /** @src 62:19526:19585  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment" */ expr_1
                                                        case /** @src 62:19522:20167  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) {..." */ 0 {
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            _3 := 0
                                                            _3 := 0
                                                            /// @src 62:19761:20167  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) {..."
                                                            switch /** @src 62:19765:19816  "policy.module == IntentTypesV2.PolicyModule.Payroll" */ eq(value_1, /** @src 62:19782:19816  "IntentTypesV2.PolicyModule.Payroll" */ 8)
                                                            case /** @src 62:19761:20167  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) {..." */ 0 {
                                                                /// @src 62:20068:20085  "policy.moduleData"
                                                                let expr_offset_52, expr_length_27 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:20068:20085  "policy.moduleData" */ 164))
                                                                /// @src 62:20057:20156  "abi.decode(policy.moduleData, (bytes32, address, address, uint256, uint48, uint48, uint48, uint32))"
                                                                let expr_component_21, expr_component_22, expr_component_23, expr_component_24, expr_component_25, expr_component_26, expr_component_27, expr_component_28 := abi_decode_bytes32t_address_payablet_address_payablet_uint256t_uint48t_uint48t_uint48t_uint32(expr_offset_52, add(expr_offset_52, expr_length_27))
                                                                /// @src 62:20005:20156  "(, asset, recipient, maximum,,,,) =..."
                                                                var_maximum := expr_component_24
                                                                var_recipient := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:20005:20156  "(, asset, recipient, maximum,,,,) =..." */ expr_component_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                /// @src 62:20005:20156  "(, asset, recipient, maximum,,,,) =..."
                                                                var_asset := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:20005:20156  "(, asset, recipient, maximum,,,,) =..." */ expr_component_22, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            }
                                                            default /// @src 62:19761:20167  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) {..."
                                                            {
                                                                /// @src 62:19893:19910  "policy.moduleData"
                                                                let expr_offset_53, expr_length_28 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:19893:19910  "policy.moduleData" */ 164))
                                                                /// @src 62:19882:19974  "abi.decode(policy.moduleData, (address, address, uint256, bytes32, uint256, uint48, uint48))"
                                                                let expr_component_29, expr_component_30, expr_component_31, expr_component_32, expr_component_33, expr_component_34, expr_component_35 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_uint256t_uint48t_uint48(expr_offset_53, add(expr_offset_53, expr_length_28))
                                                                /// @src 62:19832:19974  "(asset, recipient, maximum,,,,) =..."
                                                                var_maximum := expr_component_31
                                                                var_recipient := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:19832:19974  "(asset, recipient, maximum,,,,) =..." */ expr_component_30, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                /// @src 62:19832:19974  "(asset, recipient, maximum,,,,) =..."
                                                                var_asset := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:19832:19974  "(asset, recipient, maximum,,,,) =..." */ expr_component_29, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            }
                                                        }
                                                        default /// @src 62:19522:20167  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) {..."
                                                        {
                                                            /// @src 62:19662:19679  "policy.moduleData"
                                                            let expr_offset_54, expr_length_29 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:19662:19679  "policy.moduleData" */ 164))
                                                            /// @src 62:19651:19744  "abi.decode(policy.moduleData, (address, address, uint256, bytes32, bytes32, uint48, uint256))"
                                                            let expr_component_36, expr_component_37, expr_component_38, expr_component_39, expr_component_40, expr_component_41, expr_component_42 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_bytes32t_uint48t_uint256(expr_offset_54, add(expr_offset_54, expr_length_29))
                                                            /// @src 62:19601:19744  "(asset, recipient, maximum,,,,) =..."
                                                            var_maximum := expr_component_38
                                                            var_recipient := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:19601:19744  "(asset, recipient, maximum,,,,) =..." */ expr_component_37, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            /// @src 62:19601:19744  "(asset, recipient, maximum,,,,) =..."
                                                            var_asset := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:19601:19744  "(asset, recipient, maximum,,,,) =..." */ expr_component_36, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                        }
                                                        /// @src 62:20193:20210  "calls.length != 1"
                                                        let _34 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), 1)
                                                        /// @src 62:20193:20238  "calls.length != 1 || calls[0].target != asset"
                                                        let expr_17 := /** @src 62:20193:20210  "calls.length != 1" */ iszero(_34)
                                                        /// @src 62:20193:20238  "calls.length != 1 || calls[0].target != asset"
                                                        if _34
                                                        {
                                                            /// @src 62:20214:20229  "calls[0].target"
                                                            let expr_18 := read_from_calldatat_address(/** @src 62:20214:20222  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80)))))
                                                            /// @src 62:20193:20238  "calls.length != 1 || calls[0].target != asset"
                                                            expr_17 := /** @src 62:20214:20238  "calls[0].target != asset" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:20214:20238  "calls[0].target != asset" */ expr_18, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:20214:20238  "calls[0].target != asset" */ var_asset, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                                                        }
                                                        /// @src 62:20193:20261  "calls.length != 1 || calls[0].target != asset || calls[0].value != 0"
                                                        let expr_19 := expr_17
                                                        if iszero(expr_17)
                                                        {
                                                            expr_19 := /** @src 62:20242:20261  "calls[0].value != 0" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:20242:20256  "calls[0].value" */ add(/** @src 62:20242:20250  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80)))), 0x20))))
                                                        }
                                                        /// @src 62:20193:20291  "calls.length != 1 || calls[0].target != asset || calls[0].value != 0 || calls[0].data.length != 68"
                                                        let expr_20 := expr_19
                                                        if iszero(expr_19)
                                                        {
                                                            /// @src 62:20265:20273  "calls[0]"
                                                            let expr_offset_55 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                            /// @src 62:20265:20278  "calls[0].data"
                                                            let expr_offset_56, expr_length_30 := access_calldata_tail_bytes_calldata(expr_offset_55, add(expr_offset_55, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:20193:20291  "calls.length != 1 || calls[0].target != asset || calls[0].value != 0 || calls[0].data.length != 68"
                                                            expr_20 := /** @src 62:20265:20291  "calls[0].data.length != 68" */ iszero(eq(expr_length_30, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                                        }
                                                        /// @src 62:20193:20356  "calls.length != 1 || calls[0].target != asset || calls[0].value != 0 || calls[0].data.length != 68..."
                                                        let expr_21 := expr_20
                                                        if iszero(expr_20)
                                                        {
                                                            /// @src 62:20321:20329  "calls[0]"
                                                            let expr_offset_57 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                            /// @src 62:20321:20334  "calls[0].data"
                                                            let expr_offset_58, expr_length_31 := access_calldata_tail_bytes_calldata(expr_offset_57, add(expr_offset_57, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:20311:20335  "_selector(calls[0].data)"
                                                            let var_selector_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:41893:41908  "bytes4 selector"
                                                            var_selector_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                            if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_31, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                            /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                            {
                                                                /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                var_selector_4 := calldataload(expr_offset_58)
                                                            }
                                                            /// @src 62:20193:20356  "calls.length != 1 || calls[0].target != asset || calls[0].value != 0 || calls[0].data.length != 68..."
                                                            expr_21 := /** @src 62:20311:20356  "_selector(calls[0].data) != TRANSFER_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:20311:20356  "_selector(calls[0].data) != TRANSFER_SELECTOR" */ var_selector_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:709:733  "IERC20.transfer.selector" */ shl(224, 0xa9059cbb)))
                                                        }
                                                        /// @src 62:20176:20497  "if (..."
                                                        if expr_21
                                                        {
                                                            /// @src 62:20453:20484  "abi.encode(calls.length, asset)"
                                                            let expr_mpos_11 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                            /// @src 62:20453:20484  "abi.encode(calls.length, asset)"
                                                            let _35 := add(expr_mpos_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                            /// @src 62:20453:20484  "abi.encode(calls.length, asset)"
                                                            let _36 := sub(abi_encode_uint256_address(_35, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), /** @src 62:20453:20484  "abi.encode(calls.length, asset)" */ var_asset), expr_mpos_11)
                                                            mstore(expr_mpos_11, add(_36, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                            /// @src 62:20453:20484  "abi.encode(calls.length, asset)"
                                                            finalize_allocation(expr_mpos_11, _36)
                                                            /// @src 62:20443:20485  "keccak256(abi.encode(calls.length, asset))"
                                                            fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _35, mload(/** @src 62:20443:20485  "keccak256(abi.encode(calls.length, asset))" */ expr_mpos_11)))
                                                        }
                                                        /// @src 62:20561:20569  "calls[0]"
                                                        let expr_offset_59 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                        /// @src 62:20561:20574  "calls[0].data"
                                                        let expr_offset_60, expr_length_32 := access_calldata_tail_bytes_calldata(expr_offset_59, add(expr_offset_59, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                        /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                        if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_32)
                                                        {
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            revert(0, 0)
                                                        }
                                                        /// @src 62:20550:20599  "abi.decode(calls[0].data[4:], (address, uint256))"
                                                        let expr_component_43, expr_component_44 := abi_decode_address_payablet_uint256(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_60, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:20550:20599  "abi.decode(calls[0].data[4:], (address, uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_60, expr_length_32))
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        let _37 := and(/** @src 62:20506:20599  "(address actualRecipient, uint256 amount) = abi.decode(calls[0].data[4:], (address, uint256))" */ expr_component_43, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                        /// @src 62:20609:20808  "if (actualRecipient != recipient) {..."
                                                        if /** @src 62:20613:20641  "actualRecipient != recipient" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _37, and(/** @src 62:20613:20641  "actualRecipient != recipient" */ var_recipient, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                                                        /// @src 62:20609:20808  "if (actualRecipient != recipient) {..."
                                                        {
                                                            /// @src 62:20744:20782  "abi.encode(actualRecipient, recipient)"
                                                            let expr_mpos_12 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                            /// @src 62:20744:20782  "abi.encode(actualRecipient, recipient)"
                                                            let _38 := add(expr_mpos_12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                            /// @src 62:20744:20782  "abi.encode(actualRecipient, recipient)"
                                                            let _39 := sub(abi_encode_address_address(_38, _37, var_recipient), expr_mpos_12)
                                                            mstore(expr_mpos_12, add(_39, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                            /// @src 62:20744:20782  "abi.encode(actualRecipient, recipient)"
                                                            finalize_allocation(expr_mpos_12, _39)
                                                            /// @src 62:20734:20783  "keccak256(abi.encode(actualRecipient, recipient))"
                                                            fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _38, mload(/** @src 62:20734:20783  "keccak256(abi.encode(actualRecipient, recipient))" */ expr_mpos_12)))
                                                        }
                                                        /// @src 62:20817:20965  "if (amount > maximum) {..."
                                                        if /** @src 62:20821:20837  "amount > maximum" */ gt(expr_component_44, var_maximum)
                                                        /// @src 62:20817:20965  "if (amount > maximum) {..."
                                                        {
                                                            /// @src 62:20925:20952  "abi.encode(amount, maximum)"
                                                            let expr_mpos_13 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                            /// @src 62:20925:20952  "abi.encode(amount, maximum)"
                                                            let _40 := add(expr_mpos_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                            /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                            mstore(_40, expr_component_44)
                                                            mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:20925:20952  "abi.encode(amount, maximum)" */ expr_mpos_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_maximum)
                                                            /// @src 62:20925:20952  "abi.encode(amount, maximum)"
                                                            mstore(expr_mpos_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                            /// @src 62:20925:20952  "abi.encode(amount, maximum)"
                                                            finalize_allocation(expr_mpos_13, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                            /// @src 62:20915:20953  "keccak256(abi.encode(amount, maximum))"
                                                            fun_violate_31678(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _40, mload(/** @src 62:20915:20953  "keccak256(abi.encode(amount, maximum))" */ expr_mpos_13)))
                                                        }
                                                    }
                                                }
                                                default /// @src 62:13983:14791  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..."
                                                {
                                                    /// @src 62:24471:24488  "policy.moduleData"
                                                    let expr_offset_61, expr_length_33 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:24471:24488  "policy.moduleData" */ 164))
                                                    /// @src 62:24460:24536  "abi.decode(policy.moduleData, (address, address, bytes32, uint256, uint256))"
                                                    let expr_component_45, expr_component_46, expr_component_47, expr_component_48, expr_component_49 := abi_decode_address_payablet_address_payablet_bytes32t_uint256t_uint256(expr_offset_61, add(expr_offset_61, expr_length_33))
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    let _41 := and(/** @src 62:24438:24536  "(address asset,,,,) = abi.decode(policy.moduleData, (address, address, bytes32, uint256, uint256))" */ expr_component_45, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                    /// @src 62:24572:24599  "_yieldVaults(policy, asset)"
                                                    let expr_mpos_14 := fun_yieldVaults(_1, _41)
                                                    /// @src 62:24609:24625  "uint256 deposits"
                                                    let var_deposits := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:24609:24625  "uint256 deposits"
                                                    var_deposits := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:24635:24654  "uint256 withdrawals"
                                                    let var_withdrawals := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:24635:24654  "uint256 withdrawals"
                                                    var_withdrawals := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:24669:24678  "uint256 i"
                                                    let var_i_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:24669:24678  "uint256 i"
                                                    var_i_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:24664:26642  "for (uint256 i; i < calls.length; ++i) {..."
                                                    for { }
                                                    /** @src 62:24680:24696  "i < calls.length" */ lt(var_i_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))))
                                                    /// @src 62:24669:24678  "uint256 i"
                                                    {
                                                        /// @src 62:24698:24701  "++i"
                                                        var_i_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:24698:24701  "++i" */ var_i_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                                                    }
                                                    /// @src 62:24698:24701  "++i"
                                                    {
                                                        /// @src 62:24717:25353  "if (calls[i].target == asset) {..."
                                                        if /** @src 62:24721:24745  "calls[i].target == asset" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:24721:24736  "calls[i].target" */ read_from_calldatat_address(/** @src 62:24721:24729  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:24721:24729  "calls[i]" */ var_i_1)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:24721:24745  "calls[i].target == asset" */ _41)
                                                        /// @src 62:24717:25353  "if (calls[i].target == asset) {..."
                                                        {
                                                            /// @src 62:24769:24788  "calls[i].value != 0"
                                                            let _42 := iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:24769:24783  "calls[i].value" */ add(/** @src 62:24769:24777  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:24769:24777  "calls[i]" */ var_i_1), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)))
                                                            /// @src 62:24769:24818  "calls[i].value != 0 || calls[i].data.length != 68"
                                                            let expr_22 := /** @src 62:24769:24788  "calls[i].value != 0" */ iszero(_42)
                                                            /// @src 62:24769:24818  "calls[i].value != 0 || calls[i].data.length != 68"
                                                            if _42
                                                            {
                                                                /// @src 62:24792:24800  "calls[i]"
                                                                let expr_offset_62 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:24792:24800  "calls[i]" */ var_i_1)
                                                                /// @src 62:24792:24805  "calls[i].data"
                                                                let expr_offset_63, expr_length_34 := access_calldata_tail_bytes_calldata(expr_offset_62, add(expr_offset_62, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                /// @src 62:24769:24818  "calls[i].value != 0 || calls[i].data.length != 68"
                                                                expr_22 := /** @src 62:24792:24818  "calls[i].data.length != 68" */ iszero(eq(expr_length_34, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                                            }
                                                            /// @src 62:24769:24866  "calls[i].value != 0 || calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                            let expr_23 := expr_22
                                                            if iszero(expr_22)
                                                            {
                                                                /// @src 62:24832:24840  "calls[i]"
                                                                let expr_offset_64 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:24832:24840  "calls[i]" */ var_i_1)
                                                                /// @src 62:24832:24845  "calls[i].data"
                                                                let expr_offset_65, expr_length_35 := access_calldata_tail_bytes_calldata(expr_offset_64, add(expr_offset_64, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                /// @src 62:24822:24846  "_selector(calls[i].data)"
                                                                let var_selector_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                /// @src 62:41893:41908  "bytes4 selector"
                                                                var_selector_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                                /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_35, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                                /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                {
                                                                    /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                    var_selector_5 := calldataload(expr_offset_65)
                                                                }
                                                                /// @src 62:24769:24866  "calls[i].value != 0 || calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                                expr_23 := /** @src 62:24822:24866  "_selector(calls[i].data) != APPROVE_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:24822:24866  "_selector(calls[i].data) != APPROVE_SELECTOR" */ var_selector_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:782:805  "IERC20.approve.selector" */ shl(224, 0x095ea7b3)))
                                                            }
                                                            /// @src 62:24765:24996  "if (calls[i].value != 0 || calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR) {..."
                                                            if expr_23
                                                            {
                                                                /// @src 62:24962:24970  "calls[i]"
                                                                let expr_offset_66 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:24962:24970  "calls[i]" */ var_i_1)
                                                                /// @src 62:24962:24975  "calls[i].data"
                                                                let expr_offset_67, expr_length_36 := access_calldata_tail_bytes_calldata(expr_offset_66, add(expr_offset_66, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                /// @src 62:24952:24976  "keccak256(calls[i].data)"
                                                                let _mpos_7 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:24952:24976  "keccak256(calls[i].data)" */ expr_offset_67, expr_length_36, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                /// @src 62:24952:24976  "keccak256(calls[i].data)"
                                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:24952:24976  "keccak256(calls[i].data)" */ _mpos_7, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:24952:24976  "keccak256(calls[i].data)" */ _mpos_7)))
                                                            }
                                                            /// @src 62:25045:25053  "calls[i]"
                                                            let expr_offset_68 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25045:25053  "calls[i]" */ var_i_1)
                                                            /// @src 62:25045:25058  "calls[i].data"
                                                            let expr_offset_69, expr_length_37 := access_calldata_tail_bytes_calldata(expr_offset_68, add(expr_offset_68, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                            if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_37)
                                                            {
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                revert(0, 0)
                                                            }
                                                            /// @src 62:25034:25083  "abi.decode(calls[i].data[4:], (address, uint256))"
                                                            let expr_component_50, expr_component_51 := abi_decode_address_payablet_uint256(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_69, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:25034:25083  "abi.decode(calls[i].data[4:], (address, uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_69, expr_length_37))
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            let _43 := and(/** @src 62:25013:25083  "(address spender,) = abi.decode(calls[i].data[4:], (address, uint256))" */ expr_component_50, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            /// @src 62:25105:25177  "!_contains(vaults, spender) || !_hasAllowance(policy, asset, spender, 0)"
                                                            let expr_24 := /** @src 62:25105:25132  "!_contains(vaults, spender)" */ iszero(/** @src 62:25106:25132  "_contains(vaults, spender)" */ fun_contains(expr_mpos_14, _43))
                                                            /// @src 62:25105:25177  "!_contains(vaults, spender) || !_hasAllowance(policy, asset, spender, 0)"
                                                            if /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ iszero(expr_24)
                                                            /// @src 62:25105:25177  "!_contains(vaults, spender) || !_hasAllowance(policy, asset, spender, 0)"
                                                            {
                                                                expr_24 := /** @src 62:25136:25177  "!_hasAllowance(policy, asset, spender, 0)" */ iszero(/** @src 62:25137:25177  "_hasAllowance(policy, asset, spender, 0)" */ fun_hasAllowance_31680(_1, _41, _43))
                                                            }
                                                            /// @src 62:25101:25313  "if (!_contains(vaults, spender) || !_hasAllowance(policy, asset, spender, 0)) {..."
                                                            if expr_24
                                                            {
                                                                /// @src 62:25273:25292  "abi.encode(spender)"
                                                                let expr_mpos_15 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                /// @src 62:25273:25292  "abi.encode(spender)"
                                                                let _44 := add(expr_mpos_15, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                mstore(_44, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _43)
                                                                /// @src 62:25273:25292  "abi.encode(spender)"
                                                                mstore(expr_mpos_15, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                /// @src 62:25273:25292  "abi.encode(spender)"
                                                                finalize_allocation(expr_mpos_15, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                /// @src 62:25263:25293  "keccak256(abi.encode(spender))"
                                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _44, mload(/** @src 62:25263:25293  "keccak256(abi.encode(spender))" */ expr_mpos_15)))
                                                            }
                                                            /// @src 62:25330:25338  "continue"
                                                            continue
                                                        }
                                                        /// @src 62:25370:25428  "!_contains(vaults, calls[i].target) || calls[i].value != 0"
                                                        let expr_25 := /** @src 62:25370:25405  "!_contains(vaults, calls[i].target)" */ iszero(/** @src 62:25371:25405  "_contains(vaults, calls[i].target)" */ fun_contains(expr_mpos_14, /** @src 62:25389:25404  "calls[i].target" */ read_from_calldatat_address(/** @src 62:25389:25397  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25389:25397  "calls[i]" */ var_i_1))))
                                                        /// @src 62:25370:25428  "!_contains(vaults, calls[i].target) || calls[i].value != 0"
                                                        if /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ iszero(expr_25)
                                                        /// @src 62:25370:25428  "!_contains(vaults, calls[i].target) || calls[i].value != 0"
                                                        {
                                                            expr_25 := /** @src 62:25409:25428  "calls[i].value != 0" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:25409:25423  "calls[i].value" */ add(/** @src 62:25409:25417  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25409:25417  "calls[i]" */ var_i_1), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20))))
                                                        }
                                                        /// @src 62:25366:25567  "if (!_contains(vaults, calls[i].target) || calls[i].value != 0) {..."
                                                        if expr_25
                                                        {
                                                            /// @src 62:25534:25549  "calls[i].target"
                                                            let expr_26 := read_from_calldatat_address(/** @src 62:25534:25542  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25534:25542  "calls[i]" */ var_i_1))
                                                            /// @src 62:25520:25550  "abi.encode(i, calls[i].target)"
                                                            let expr_mpos_16 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                            /// @src 62:25520:25550  "abi.encode(i, calls[i].target)"
                                                            let _45 := add(expr_mpos_16, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                            /// @src 62:25520:25550  "abi.encode(i, calls[i].target)"
                                                            let _46 := sub(abi_encode_uint256_address(_45, var_i_1, expr_26), expr_mpos_16)
                                                            mstore(expr_mpos_16, add(_46, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                            /// @src 62:25520:25550  "abi.encode(i, calls[i].target)"
                                                            finalize_allocation(expr_mpos_16, _46)
                                                            /// @src 62:25510:25551  "keccak256(abi.encode(i, calls[i].target))"
                                                            fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _45, mload(/** @src 62:25510:25551  "keccak256(abi.encode(i, calls[i].target))" */ expr_mpos_16)))
                                                        }
                                                        /// @src 62:25608:25616  "calls[i]"
                                                        let expr_offset_70 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25608:25616  "calls[i]" */ var_i_1)
                                                        /// @src 62:25608:25621  "calls[i].data"
                                                        let expr_offset_71, expr_length_38 := access_calldata_tail_bytes_calldata(expr_offset_70, add(expr_offset_70, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                        /// @src 62:25598:25622  "_selector(calls[i].data)"
                                                        let var_selector_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                        /// @src 62:41893:41908  "bytes4 selector"
                                                        var_selector_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                        /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                        if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_38, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                        /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                        {
                                                            /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                            var_selector_6 := calldataload(expr_offset_71)
                                                        }
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        let cleaned := and(var_selector_6, shl(224, 0xffffffff))
                                                        /// @src 62:25640:25698  "selector == DEPOSIT_SELECTOR && calls[i].data.length == 68"
                                                        let expr_27 := /** @src 62:25640:25668  "selector == DEPOSIT_SELECTOR" */ eq(cleaned, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x6e553f65))
                                                        /// @src 62:25640:25698  "selector == DEPOSIT_SELECTOR && calls[i].data.length == 68"
                                                        if expr_27
                                                        {
                                                            /// @src 62:25672:25680  "calls[i]"
                                                            let expr_offset_72 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25672:25680  "calls[i]" */ var_i_1)
                                                            /// @src 62:25672:25685  "calls[i].data"
                                                            let expr_offset_73, expr_length_39 := access_calldata_tail_bytes_calldata(expr_offset_72, add(expr_offset_72, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:25640:25698  "selector == DEPOSIT_SELECTOR && calls[i].data.length == 68"
                                                            expr_27 := /** @src 62:25672:25698  "calls[i].data.length == 68" */ eq(expr_length_39, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
                                                        }
                                                        /// @src 62:25636:26632  "if (selector == DEPOSIT_SELECTOR && calls[i].data.length == 68) {..."
                                                        switch expr_27
                                                        case 0 {
                                                            /// @src 62:26018:26078  "selector == WITHDRAW_SELECTOR && calls[i].data.length == 100"
                                                            let expr_28 := /** @src 62:26018:26047  "selector == WITHDRAW_SELECTOR" */ eq(cleaned, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(226, 0x2d182be5))
                                                            /// @src 62:26018:26078  "selector == WITHDRAW_SELECTOR && calls[i].data.length == 100"
                                                            if expr_28
                                                            {
                                                                /// @src 62:26051:26059  "calls[i]"
                                                                let expr_offset_74 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:26051:26059  "calls[i]" */ var_i_1)
                                                                /// @src 62:26051:26064  "calls[i].data"
                                                                let expr_offset_75, expr_length_40 := access_calldata_tail_bytes_calldata(expr_offset_74, add(expr_offset_74, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                /// @src 62:26018:26078  "selector == WITHDRAW_SELECTOR && calls[i].data.length == 100"
                                                                expr_28 := /** @src 62:26051:26078  "calls[i].data.length == 100" */ eq(expr_length_40, /** @src 62:26075:26078  "100" */ 0x64)
                                                            }
                                                            /// @src 62:26014:26632  "if (selector == WITHDRAW_SELECTOR && calls[i].data.length == 100) {..."
                                                            switch expr_28
                                                            case 0 {
                                                                /// @src 62:26602:26610  "calls[i]"
                                                                let expr_offset_76 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:26602:26610  "calls[i]" */ var_i_1)
                                                                /// @src 62:26602:26615  "calls[i].data"
                                                                let expr_offset_77, expr_length_41 := access_calldata_tail_bytes_calldata(expr_offset_76, add(expr_offset_76, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                /// @src 62:26592:26616  "keccak256(calls[i].data)"
                                                                let _mpos_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:26592:26616  "keccak256(calls[i].data)" */ expr_offset_77, expr_length_41, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                                /// @src 62:26592:26616  "keccak256(calls[i].data)"
                                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:26592:26616  "keccak256(calls[i].data)" */ _mpos_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:26592:26616  "keccak256(calls[i].data)" */ _mpos_8)))
                                                            }
                                                            default /// @src 62:26014:26632  "if (selector == WITHDRAW_SELECTOR && calls[i].data.length == 100) {..."
                                                            {
                                                                /// @src 62:26153:26161  "calls[i]"
                                                                let expr_offset_78 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:26153:26161  "calls[i]" */ var_i_1)
                                                                /// @src 62:26153:26166  "calls[i].data"
                                                                let expr_offset_79, expr_length_42 := access_calldata_tail_bytes_calldata(expr_offset_78, add(expr_offset_78, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                                /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                                if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_42)
                                                                {
                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                    revert(0, 0)
                                                                }
                                                                /// @src 62:26142:26200  "abi.decode(calls[i].data[4:], (uint256, address, address))"
                                                                let expr_component_52, expr_component_53, expr_component_54 := abi_decode_uint256t_address_payablet_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_79, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:26142:26200  "abi.decode(calls[i].data[4:], (uint256, address, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_79, expr_length_42))
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                let _47 := and(/** @src 62:26098:26200  "(, address receiver, address sharesOwner) = abi.decode(calls[i].data[4:], (uint256, address, address))" */ expr_component_53, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                let _48 := and(/** @src 62:26098:26200  "(, address receiver, address sharesOwner) = abi.decode(calls[i].data[4:], (uint256, address, address))" */ expr_component_54, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                /// @src 62:26222:26241  "receiver != account"
                                                                let _49 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _47, /** @src 62:26222:26241  "receiver != account" */ _2)
                                                                /// @src 62:26222:26267  "receiver != account || sharesOwner != account"
                                                                let expr_29 := /** @src 62:26222:26241  "receiver != account" */ iszero(_49)
                                                                /// @src 62:26222:26267  "receiver != account || sharesOwner != account"
                                                                if _49
                                                                {
                                                                    expr_29 := /** @src 62:26245:26267  "sharesOwner != account" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _48, /** @src 62:26245:26267  "sharesOwner != account" */ _2))
                                                                }
                                                                /// @src 62:26218:26461  "if (receiver != account || sharesOwner != account) {..."
                                                                if expr_29
                                                                {
                                                                    /// @src 62:26386:26419  "abi.encode(receiver, sharesOwner)"
                                                                    let expr_mpos_17 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                    /// @src 62:26386:26419  "abi.encode(receiver, sharesOwner)"
                                                                    let _50 := add(expr_mpos_17, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                    /// @src 62:26386:26419  "abi.encode(receiver, sharesOwner)"
                                                                    let _51 := sub(abi_encode_address_address(_50, _47, _48), expr_mpos_17)
                                                                    mstore(expr_mpos_17, add(_51, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                                    /// @src 62:26386:26419  "abi.encode(receiver, sharesOwner)"
                                                                    finalize_allocation(expr_mpos_17, _51)
                                                                    /// @src 62:26376:26420  "keccak256(abi.encode(receiver, sharesOwner))"
                                                                    fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _50, mload(/** @src 62:26376:26420  "keccak256(abi.encode(receiver, sharesOwner))" */ expr_mpos_17)))
                                                                }
                                                                /// @src 62:26478:26491  "++withdrawals"
                                                                var_withdrawals := increment_uint256(var_withdrawals)
                                                            }
                                                        }
                                                        default /// @src 62:25636:26632  "if (selector == DEPOSIT_SELECTOR && calls[i].data.length == 68) {..."
                                                        {
                                                            /// @src 62:25752:25760  "calls[i]"
                                                            let expr_offset_80 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:25752:25760  "calls[i]" */ var_i_1)
                                                            /// @src 62:25752:25765  "calls[i].data"
                                                            let expr_offset_81, expr_length_43 := access_calldata_tail_bytes_calldata(expr_offset_80, add(expr_offset_80, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                            if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_43)
                                                            {
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                revert(0, 0)
                                                            }
                                                            /// @src 62:25741:25790  "abi.decode(calls[i].data[4:], (uint256, address))"
                                                            let expr_component_55, expr_component_56 := abi_decode_uint256t_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_81, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:25741:25790  "abi.decode(calls[i].data[4:], (uint256, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_81, expr_length_43))
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            let _52 := and(/** @src 62:25718:25790  "(, address receiver) = abi.decode(calls[i].data[4:], (uint256, address))" */ expr_component_56, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            /// @src 62:25808:25966  "if (receiver != account) {..."
                                                            if /** @src 62:25812:25831  "receiver != account" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _52, _2))
                                                            /// @src 62:25808:25966  "if (receiver != account) {..."
                                                            {
                                                                /// @src 62:25925:25945  "abi.encode(receiver)"
                                                                let expr_mpos_18 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                /// @src 62:25925:25945  "abi.encode(receiver)"
                                                                let _53 := add(expr_mpos_18, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                mstore(_53, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _52)
                                                                /// @src 62:25925:25945  "abi.encode(receiver)"
                                                                mstore(expr_mpos_18, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                                /// @src 62:25925:25945  "abi.encode(receiver)"
                                                                finalize_allocation(expr_mpos_18, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                /// @src 62:25915:25946  "keccak256(abi.encode(receiver))"
                                                                fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _53, mload(/** @src 62:25915:25946  "keccak256(abi.encode(receiver))" */ expr_mpos_18)))
                                                            }
                                                            /// @src 62:25983:25993  "++deposits"
                                                            var_deposits := increment_uint256(var_deposits)
                                                        }
                                                    }
                                                    /// @src 62:26655:26688  "deposits == 0 || withdrawals == 0"
                                                    let expr_30 := /** @src 62:26655:26668  "deposits == 0" */ iszero(var_deposits)
                                                    /// @src 62:26655:26688  "deposits == 0 || withdrawals == 0"
                                                    if iszero(expr_30)
                                                    {
                                                        expr_30 := /** @src 62:26672:26688  "withdrawals == 0" */ iszero(var_withdrawals)
                                                    }
                                                    /// @src 62:26651:26855  "if (deposits == 0 || withdrawals == 0) {..."
                                                    if expr_30
                                                    {
                                                        /// @src 62:26796:26829  "abi.encode(deposits, withdrawals)"
                                                        let expr_mpos_19 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                        /// @src 62:26796:26829  "abi.encode(deposits, withdrawals)"
                                                        let _54 := add(expr_mpos_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                        mstore(_54, var_deposits)
                                                        mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:26796:26829  "abi.encode(deposits, withdrawals)" */ expr_mpos_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_withdrawals)
                                                        /// @src 62:26796:26829  "abi.encode(deposits, withdrawals)"
                                                        mstore(expr_mpos_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                        /// @src 62:26796:26829  "abi.encode(deposits, withdrawals)"
                                                        finalize_allocation(expr_mpos_19, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                        /// @src 62:26786:26830  "keccak256(abi.encode(deposits, withdrawals))"
                                                        let _55 := keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _54, mload(/** @src 62:26786:26830  "keccak256(abi.encode(deposits, withdrawals))" */ expr_mpos_19))
                                                        /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                                        let _56 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                        /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ shl(224, 0x95e83831))
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        _56 := 0
                                                        mstore(4, /** @src 62:26730:26784  "ICresnexIntentLockV2.ViolationCode.PolicyModuleFailure" */ 11)
                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ _55)
                                                        /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 68)
                                                    }
                                                }
                                            }
                                            default /// @src 62:13845:14791  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) {..."
                                            {
                                                /// @src 62:23547:23564  "policy.moduleData"
                                                let _57 := add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:23547:23564  "policy.moduleData" */ 164)
                                                let expr_offset_82, expr_length_44 := access_calldata_tail_bytes_calldata(_1, _57)
                                                /// @src 62:23523:23621  "abi.decode(..."
                                                let expr_component_57, expr_component_58, expr_component_59, expr_component_60, expr_component_61 := abi_decode_address_payablet_address_payablet_address_payablet_uint256t_uint256(expr_offset_82, add(expr_offset_82, expr_length_44))
                                                /// @src 62:23648:23665  "calls.length != 1"
                                                let _58 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), 1)
                                                /// @src 62:23648:23693  "calls.length != 1 || calls[0].target != vault"
                                                let expr_31 := /** @src 62:23648:23665  "calls.length != 1" */ iszero(_58)
                                                /// @src 62:23648:23693  "calls.length != 1 || calls[0].target != vault"
                                                if _58
                                                {
                                                    expr_31 := /** @src 62:23669:23693  "calls[0].target != vault" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:23669:23684  "calls[0].target" */ read_from_calldatat_address(/** @src 62:23669:23677  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))), sub(shl(160, 1), 1)), and(/** @src 62:23483:23621  "(address vault,, address recipient,,) = abi.decode(..." */ expr_component_57, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                                                }
                                                /// @src 62:23648:23716  "calls.length != 1 || calls[0].target != vault || calls[0].value != 0"
                                                let expr_32 := expr_31
                                                if iszero(expr_31)
                                                {
                                                    expr_32 := /** @src 62:23697:23716  "calls[0].value != 0" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:23697:23711  "calls[0].value" */ add(/** @src 62:23697:23705  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80)))), 0x20))))
                                                }
                                                /// @src 62:23648:23747  "calls.length != 1 || calls[0].target != vault || calls[0].value != 0 || calls[0].data.length != 100"
                                                let expr_33 := expr_32
                                                if iszero(expr_32)
                                                {
                                                    /// @src 62:23720:23728  "calls[0]"
                                                    let expr_offset_83 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                    /// @src 62:23720:23733  "calls[0].data"
                                                    let expr_offset_84, expr_length_45 := access_calldata_tail_bytes_calldata(expr_offset_83, add(expr_offset_83, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                    /// @src 62:23648:23747  "calls.length != 1 || calls[0].target != vault || calls[0].value != 0 || calls[0].data.length != 100"
                                                    expr_33 := /** @src 62:23720:23747  "calls[0].data.length != 100" */ iszero(eq(expr_length_45, /** @src 62:23744:23747  "100" */ 0x64))
                                                }
                                                /// @src 62:23648:23812  "calls.length != 1 || calls[0].target != vault || calls[0].value != 0 || calls[0].data.length != 100..."
                                                let expr_34 := expr_33
                                                if iszero(expr_33)
                                                {
                                                    /// @src 62:23777:23785  "calls[0]"
                                                    let expr_offset_85 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                    /// @src 62:23777:23790  "calls[0].data"
                                                    let expr_offset_86, expr_length_46 := access_calldata_tail_bytes_calldata(expr_offset_85, add(expr_offset_85, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                    /// @src 62:23767:23791  "_selector(calls[0].data)"
                                                    let var_selector_7 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:41893:41908  "bytes4 selector"
                                                    var_selector_7 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                    if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_46, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                    {
                                                        /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                        var_selector_7 := calldataload(expr_offset_86)
                                                    }
                                                    /// @src 62:23648:23812  "calls.length != 1 || calls[0].target != vault || calls[0].value != 0 || calls[0].data.length != 100..."
                                                    expr_34 := /** @src 62:23767:23812  "_selector(calls[0].data) != WITHDRAW_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:23767:23812  "_selector(calls[0].data) != WITHDRAW_SELECTOR" */ var_selector_7, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), shl(226, 0x2d182be5)))
                                                }
                                                /// @src 62:23631:23939  "if (..."
                                                if expr_34
                                                {
                                                    /// @src 62:23909:23926  "policy.moduleData"
                                                    let expr_offset_87, expr_length_47 := access_calldata_tail_bytes_calldata(_1, _57)
                                                    /// @src 62:23899:23927  "keccak256(policy.moduleData)"
                                                    let _mpos_9 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:23899:23927  "keccak256(policy.moduleData)" */ expr_offset_87, expr_length_47, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                    /// @src 62:23899:23927  "keccak256(policy.moduleData)"
                                                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:23899:23927  "keccak256(policy.moduleData)" */ _mpos_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:23899:23927  "keccak256(policy.moduleData)" */ _mpos_9)))
                                                }
                                                /// @src 62:24003:24011  "calls[0]"
                                                let expr_offset_88 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                                /// @src 62:24003:24016  "calls[0].data"
                                                let expr_offset_89, expr_length_48 := access_calldata_tail_bytes_calldata(expr_offset_88, add(expr_offset_88, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_48)
                                                {
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    revert(0, 0)
                                                }
                                                /// @src 62:23992:24050  "abi.decode(calls[0].data[4:], (uint256, address, address))"
                                                let expr_component_62, expr_component_63, expr_component_64 := abi_decode_uint256t_address_payablet_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_89, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:23992:24050  "abi.decode(calls[0].data[4:], (uint256, address, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_89, expr_length_48))
                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                let _59 := and(/** @src 62:23948:24050  "(, address receiver, address sharesOwner) = abi.decode(calls[0].data[4:], (uint256, address, address))" */ expr_component_63, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                let _60 := and(/** @src 62:23948:24050  "(, address receiver, address sharesOwner) = abi.decode(calls[0].data[4:], (uint256, address, address))" */ expr_component_64, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                /// @src 62:24064:24085  "receiver != recipient"
                                                let _61 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _59, and(/** @src 62:23483:23621  "(address vault,, address recipient,,) = abi.decode(..." */ expr_component_59, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                /// @src 62:24064:24111  "receiver != recipient || sharesOwner != account"
                                                let expr_35 := /** @src 62:24064:24085  "receiver != recipient" */ iszero(_61)
                                                /// @src 62:24064:24111  "receiver != recipient || sharesOwner != account"
                                                if _61
                                                {
                                                    expr_35 := /** @src 62:24089:24111  "sharesOwner != account" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _60, _2))
                                                }
                                                /// @src 62:24060:24243  "if (receiver != recipient || sharesOwner != account) {..."
                                                if expr_35
                                                {
                                                    /// @src 62:24197:24230  "abi.encode(receiver, sharesOwner)"
                                                    let expr_mpos_20 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                    /// @src 62:24197:24230  "abi.encode(receiver, sharesOwner)"
                                                    let _62 := add(expr_mpos_20, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                    /// @src 62:24197:24230  "abi.encode(receiver, sharesOwner)"
                                                    let _63 := sub(abi_encode_address_address(_62, _59, _60), expr_mpos_20)
                                                    mstore(expr_mpos_20, add(_63, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                    /// @src 62:24197:24230  "abi.encode(receiver, sharesOwner)"
                                                    finalize_allocation(expr_mpos_20, _63)
                                                    /// @src 62:24187:24231  "keccak256(abi.encode(receiver, sharesOwner))"
                                                    fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _62, mload(/** @src 62:24187:24231  "keccak256(abi.encode(receiver, sharesOwner))" */ expr_mpos_20)))
                                                }
                                            }
                                        }
                                        default /// @src 62:13722:14791  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) {..."
                                        {
                                            /// @src 62:21228:21245  "policy.moduleData"
                                            let expr_offset_90, expr_length_49 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:21228:21245  "policy.moduleData" */ 164))
                                            /// @src 62:21217:21302  "abi.decode(policy.moduleData, (address, address, address, uint256, uint256, uint256))"
                                            let expr_component_65, expr_component_66, expr_component_67, expr_component_68, expr_component_69, expr_component_70 := abi_decode_address_payablet_address_payablet_address_payablet_uint256t_uint256t_uint256(expr_offset_90, add(expr_offset_90, expr_length_49))
                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                            let _64 := and(/** @src 62:21130:21302  "(address vault, address asset, address beneficiary, uint256 maxAssets,,) =..." */ expr_component_65, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                            let _65 := and(/** @src 62:21130:21302  "(address vault, address asset, address beneficiary, uint256 maxAssets,,) =..." */ expr_component_66, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                            let _66 := and(/** @src 62:21130:21302  "(address vault, address asset, address beneficiary, uint256 maxAssets,,) =..." */ expr_component_67, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                            /// @src 62:21312:21332  "uint256 depositCount"
                                            let var_depositCount := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                            /// @src 62:21312:21332  "uint256 depositCount"
                                            var_depositCount := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                            /// @src 62:21347:21356  "uint256 i"
                                            let var_i_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                            /// @src 62:21347:21356  "uint256 i"
                                            var_i_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                            /// @src 62:21342:23133  "for (uint256 i; i < calls.length; ++i) {..."
                                            for { }
                                            /** @src 62:21358:21374  "i < calls.length" */ lt(var_i_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))))
                                            /// @src 62:21347:21356  "uint256 i"
                                            {
                                                /// @src 62:21376:21379  "++i"
                                                var_i_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:21376:21379  "++i" */ var_i_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                                            }
                                            /// @src 62:21376:21379  "++i"
                                            {
                                                /// @src 62:21399:21471  "calls[i].target == vault && _selector(calls[i].data) == DEPOSIT_SELECTOR"
                                                let expr_36 := /** @src 62:21399:21423  "calls[i].target == vault" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:21399:21414  "calls[i].target" */ read_from_calldatat_address(/** @src 62:21399:21407  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:21399:21407  "calls[i]" */ var_i_2)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:21399:21423  "calls[i].target == vault" */ _64)
                                                /// @src 62:21399:21471  "calls[i].target == vault && _selector(calls[i].data) == DEPOSIT_SELECTOR"
                                                if expr_36
                                                {
                                                    /// @src 62:21437:21445  "calls[i]"
                                                    let expr_offset_91 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:21437:21445  "calls[i]" */ var_i_2)
                                                    /// @src 62:21437:21450  "calls[i].data"
                                                    let expr_offset_92, expr_length_50 := access_calldata_tail_bytes_calldata(expr_offset_91, add(expr_offset_91, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                    /// @src 62:21427:21451  "_selector(calls[i].data)"
                                                    let var_selector_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:41893:41908  "bytes4 selector"
                                                    var_selector_8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                    if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_50, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                    {
                                                        /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                        var_selector_8 := calldataload(expr_offset_92)
                                                    }
                                                    /// @src 62:21399:21471  "calls[i].target == vault && _selector(calls[i].data) == DEPOSIT_SELECTOR"
                                                    expr_36 := /** @src 62:21427:21471  "_selector(calls[i].data) == DEPOSIT_SELECTOR" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:21427:21471  "_selector(calls[i].data) == DEPOSIT_SELECTOR" */ var_selector_8, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), shl(224, 0x6e553f65))
                                                }
                                                /// @src 62:21395:23123  "if (calls[i].target == vault && _selector(calls[i].data) == DEPOSIT_SELECTOR) {..."
                                                switch expr_36
                                                case 0 {
                                                    /// @src 62:22299:23123  "if (calls[i].target == asset) {..."
                                                    switch /** @src 62:22303:22327  "calls[i].target == asset" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:22303:22318  "calls[i].target" */ read_from_calldatat_address(/** @src 62:22303:22311  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:22303:22311  "calls[i]" */ var_i_2)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), _65)
                                                    case /** @src 62:22299:23123  "if (calls[i].target == asset) {..." */ 0 {
                                                        /// @src 62:23090:23105  "calls[i].target"
                                                        let expr_37 := read_from_calldatat_address(/** @src 62:23090:23098  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:23090:23098  "calls[i]" */ var_i_2))
                                                        /// @src 62:23076:23106  "abi.encode(i, calls[i].target)"
                                                        let expr_mpos_21 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                        /// @src 62:23076:23106  "abi.encode(i, calls[i].target)"
                                                        let _67 := add(expr_mpos_21, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                        /// @src 62:23076:23106  "abi.encode(i, calls[i].target)"
                                                        let _68 := sub(abi_encode_uint256_address(_67, var_i_2, expr_37), expr_mpos_21)
                                                        mstore(expr_mpos_21, add(_68, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                        /// @src 62:23076:23106  "abi.encode(i, calls[i].target)"
                                                        finalize_allocation(expr_mpos_21, _68)
                                                        /// @src 62:23066:23107  "keccak256(abi.encode(i, calls[i].target))"
                                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _67, mload(/** @src 62:23066:23107  "keccak256(abi.encode(i, calls[i].target))" */ expr_mpos_21)))
                                                    }
                                                    default /// @src 62:22299:23123  "if (calls[i].target == asset) {..."
                                                    {
                                                        /// @src 62:22351:22370  "calls[i].value != 0"
                                                        let _69 := iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:22351:22365  "calls[i].value" */ add(/** @src 62:22351:22359  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:22351:22359  "calls[i]" */ var_i_2), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)))
                                                        /// @src 62:22351:22400  "calls[i].value != 0 || calls[i].data.length != 68"
                                                        let expr_38 := /** @src 62:22351:22370  "calls[i].value != 0" */ iszero(_69)
                                                        /// @src 62:22351:22400  "calls[i].value != 0 || calls[i].data.length != 68"
                                                        if _69
                                                        {
                                                            /// @src 62:22374:22382  "calls[i]"
                                                            let expr_offset_93 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:22374:22382  "calls[i]" */ var_i_2)
                                                            /// @src 62:22374:22387  "calls[i].data"
                                                            let expr_offset_94, expr_length_51 := access_calldata_tail_bytes_calldata(expr_offset_93, add(expr_offset_93, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:22351:22400  "calls[i].value != 0 || calls[i].data.length != 68"
                                                            expr_38 := /** @src 62:22374:22400  "calls[i].data.length != 68" */ iszero(eq(expr_length_51, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                                        }
                                                        /// @src 62:22351:22448  "calls[i].value != 0 || calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                        let expr_39 := expr_38
                                                        if iszero(expr_38)
                                                        {
                                                            /// @src 62:22414:22422  "calls[i]"
                                                            let expr_offset_95 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:22414:22422  "calls[i]" */ var_i_2)
                                                            /// @src 62:22414:22427  "calls[i].data"
                                                            let expr_offset_96, expr_length_52 := access_calldata_tail_bytes_calldata(expr_offset_95, add(expr_offset_95, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:22404:22428  "_selector(calls[i].data)"
                                                            let var_selector_9 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:41893:41908  "bytes4 selector"
                                                            var_selector_9 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                            /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                            if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_52, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                                            /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                            {
                                                                /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                                                var_selector_9 := calldataload(expr_offset_96)
                                                            }
                                                            /// @src 62:22351:22448  "calls[i].value != 0 || calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR"
                                                            expr_39 := /** @src 62:22404:22448  "_selector(calls[i].data) != APPROVE_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:22404:22448  "_selector(calls[i].data) != APPROVE_SELECTOR" */ var_selector_9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:782:805  "IERC20.approve.selector" */ shl(224, 0x095ea7b3)))
                                                        }
                                                        /// @src 62:22347:22578  "if (calls[i].value != 0 || calls[i].data.length != 68 || _selector(calls[i].data) != APPROVE_SELECTOR) {..."
                                                        if expr_39
                                                        {
                                                            /// @src 62:22544:22552  "calls[i]"
                                                            let expr_offset_97 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:22544:22552  "calls[i]" */ var_i_2)
                                                            /// @src 62:22544:22557  "calls[i].data"
                                                            let expr_offset_98, expr_length_53 := access_calldata_tail_bytes_calldata(expr_offset_97, add(expr_offset_97, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                            /// @src 62:22534:22558  "keccak256(calls[i].data)"
                                                            let _mpos_10 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:22534:22558  "keccak256(calls[i].data)" */ expr_offset_98, expr_length_53, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                            /// @src 62:22534:22558  "keccak256(calls[i].data)"
                                                            fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:22534:22558  "keccak256(calls[i].data)" */ _mpos_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:22534:22558  "keccak256(calls[i].data)" */ _mpos_10)))
                                                        }
                                                        /// @src 62:22642:22650  "calls[i]"
                                                        let expr_offset_99 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:22642:22650  "calls[i]" */ var_i_2)
                                                        /// @src 62:22642:22655  "calls[i].data"
                                                        let expr_offset_100, expr_length_54 := access_calldata_tail_bytes_calldata(expr_offset_99, add(expr_offset_99, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                        /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                        if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_54)
                                                        {
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            revert(0, 0)
                                                        }
                                                        /// @src 62:22631:22680  "abi.decode(calls[i].data[4:], (address, uint256))"
                                                        let expr_component_71, expr_component_72 := abi_decode_address_payablet_uint256(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_100, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:22631:22680  "abi.decode(calls[i].data[4:], (address, uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_100, expr_length_54))
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        let _70 := and(/** @src 62:22595:22680  "(address spender, uint256 amount) = abi.decode(calls[i].data[4:], (address, uint256))" */ expr_component_71, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                        /// @src 62:22702:22718  "spender != vault"
                                                        let _71 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _70, /** @src 62:22702:22718  "spender != vault" */ _64)
                                                        /// @src 62:22702:22740  "spender != vault || amount > maxAssets"
                                                        let expr_40 := /** @src 62:22702:22718  "spender != vault" */ iszero(_71)
                                                        /// @src 62:22702:22740  "spender != vault || amount > maxAssets"
                                                        if _71
                                                        {
                                                            expr_40 := /** @src 62:22722:22740  "amount > maxAssets" */ gt(expr_component_72, expr_component_68)
                                                        }
                                                        /// @src 62:22698:22966  "if (spender != vault || amount > maxAssets) {..."
                                                        if expr_40
                                                        {
                                                            /// @src 62:22886:22924  "abi.encode(spender, amount, maxAssets)"
                                                            let expr_mpos_22 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                            /// @src 62:22886:22924  "abi.encode(spender, amount, maxAssets)"
                                                            let _72 := add(expr_mpos_22, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                            /// @src 62:22886:22924  "abi.encode(spender, amount, maxAssets)"
                                                            let _73 := sub(abi_encode_address_uint256_uint256(_72, _70, expr_component_72, expr_component_68), expr_mpos_22)
                                                            mstore(expr_mpos_22, add(_73, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                            /// @src 62:22886:22924  "abi.encode(spender, amount, maxAssets)"
                                                            finalize_allocation(expr_mpos_22, _73)
                                                            /// @src 62:22876:22925  "keccak256(abi.encode(spender, amount, maxAssets))"
                                                            fun_violate_31665(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _72, mload(/** @src 62:22876:22925  "keccak256(abi.encode(spender, amount, maxAssets))" */ expr_mpos_22)))
                                                        }
                                                    }
                                                }
                                                default /// @src 62:21395:23123  "if (calls[i].target == vault && _selector(calls[i].data) == DEPOSIT_SELECTOR) {..."
                                                {
                                                    /// @src 62:21495:21514  "calls[i].value != 0"
                                                    let _74 := iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:21495:21509  "calls[i].value" */ add(/** @src 62:21495:21503  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:21495:21503  "calls[i]" */ var_i_2), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)))
                                                    /// @src 62:21495:21544  "calls[i].value != 0 || calls[i].data.length != 68"
                                                    let expr_41 := /** @src 62:21495:21514  "calls[i].value != 0" */ iszero(_74)
                                                    /// @src 62:21495:21544  "calls[i].value != 0 || calls[i].data.length != 68"
                                                    if _74
                                                    {
                                                        /// @src 62:21518:21526  "calls[i]"
                                                        let expr_offset_101 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:21518:21526  "calls[i]" */ var_i_2)
                                                        /// @src 62:21518:21531  "calls[i].data"
                                                        let expr_offset_102, expr_length_55 := access_calldata_tail_bytes_calldata(expr_offset_101, add(expr_offset_101, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                        /// @src 62:21495:21544  "calls[i].value != 0 || calls[i].data.length != 68"
                                                        expr_41 := /** @src 62:21518:21544  "calls[i].data.length != 68" */ iszero(eq(expr_length_55, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                                    }
                                                    /// @src 62:21491:21674  "if (calls[i].value != 0 || calls[i].data.length != 68) {..."
                                                    if expr_41
                                                    {
                                                        /// @src 62:21640:21648  "calls[i]"
                                                        let expr_offset_103 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:21640:21648  "calls[i]" */ var_i_2)
                                                        /// @src 62:21640:21653  "calls[i].data"
                                                        let expr_offset_104, expr_length_56 := access_calldata_tail_bytes_calldata(expr_offset_103, add(expr_offset_103, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                        /// @src 62:21630:21654  "keccak256(calls[i].data)"
                                                        let _mpos_11 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:21630:21654  "keccak256(calls[i].data)" */ expr_offset_104, expr_length_56, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                                        /// @src 62:21630:21654  "keccak256(calls[i].data)"
                                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:21630:21654  "keccak256(calls[i].data)" */ _mpos_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:21630:21654  "keccak256(calls[i].data)" */ _mpos_11)))
                                                    }
                                                    /// @src 62:21739:21747  "calls[i]"
                                                    let expr_offset_105 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:21739:21747  "calls[i]" */ var_i_2)
                                                    /// @src 62:21739:21752  "calls[i].data"
                                                    let expr_offset_106, expr_length_57 := access_calldata_tail_bytes_calldata(expr_offset_105, add(expr_offset_105, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                                    if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_57)
                                                    {
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        revert(0, 0)
                                                    }
                                                    /// @src 62:21728:21777  "abi.decode(calls[i].data[4:], (uint256, address))"
                                                    let expr_component_73, expr_component_74 := abi_decode_uint256t_address_payable(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_106, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:21728:21777  "abi.decode(calls[i].data[4:], (uint256, address))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_106, expr_length_57))
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    let _75 := and(/** @src 62:21691:21777  "(uint256 assets, address receiver) = abi.decode(calls[i].data[4:], (uint256, address))" */ expr_component_74, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                    /// @src 62:21795:22009  "if (assets > maxAssets) {..."
                                                    if /** @src 62:21799:21817  "assets > maxAssets" */ gt(expr_component_73, expr_component_68)
                                                    /// @src 62:21795:22009  "if (assets > maxAssets) {..."
                                                    {
                                                        /// @src 62:21938:21967  "abi.encode(assets, maxAssets)"
                                                        let expr_mpos_23 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                        /// @src 62:21938:21967  "abi.encode(assets, maxAssets)"
                                                        let _76 := add(expr_mpos_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                        mstore(_76, expr_component_73)
                                                        mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:21938:21967  "abi.encode(assets, maxAssets)" */ expr_mpos_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_68)
                                                        /// @src 62:21938:21967  "abi.encode(assets, maxAssets)"
                                                        mstore(expr_mpos_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                        /// @src 62:21938:21967  "abi.encode(assets, maxAssets)"
                                                        finalize_allocation(expr_mpos_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                                        /// @src 62:21928:21968  "keccak256(abi.encode(assets, maxAssets))"
                                                        fun_violate_31678(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _76, mload(/** @src 62:21928:21968  "keccak256(abi.encode(assets, maxAssets))" */ expr_mpos_23)))
                                                    }
                                                    /// @src 62:22026:22247  "if (receiver != beneficiary) {..."
                                                    if /** @src 62:22030:22053  "receiver != beneficiary" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _75, _66))
                                                    /// @src 62:22026:22247  "if (receiver != beneficiary) {..."
                                                    {
                                                        /// @src 62:22172:22205  "abi.encode(receiver, beneficiary)"
                                                        let expr_mpos_24 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                        /// @src 62:22172:22205  "abi.encode(receiver, beneficiary)"
                                                        let _77 := add(expr_mpos_24, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                        /// @src 62:22172:22205  "abi.encode(receiver, beneficiary)"
                                                        let _78 := sub(abi_encode_address_address(_77, _75, _66), expr_mpos_24)
                                                        mstore(expr_mpos_24, add(_78, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                        /// @src 62:22172:22205  "abi.encode(receiver, beneficiary)"
                                                        finalize_allocation(expr_mpos_24, _78)
                                                        /// @src 62:22162:22206  "keccak256(abi.encode(receiver, beneficiary))"
                                                        fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _77, mload(/** @src 62:22162:22206  "keccak256(abi.encode(receiver, beneficiary))" */ expr_mpos_24)))
                                                    }
                                                    /// @src 62:22264:22278  "++depositCount"
                                                    var_depositCount := increment_uint256(var_depositCount)
                                                }
                                            }
                                            /// @src 62:23142:23288  "if (depositCount != 1) {..."
                                            if /** @src 62:23146:23163  "depositCount != 1" */ iszero(eq(var_depositCount, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1))
                                            /// @src 62:23142:23288  "if (depositCount != 1) {..."
                                            {
                                                /// @src 62:23251:23275  "abi.encode(depositCount)"
                                                let expr_mpos_25 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                /// @src 62:23251:23275  "abi.encode(depositCount)"
                                                let _79 := add(expr_mpos_25, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                mstore(_79, var_depositCount)
                                                /// @src 62:23251:23275  "abi.encode(depositCount)"
                                                mstore(expr_mpos_25, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                                /// @src 62:23251:23275  "abi.encode(depositCount)"
                                                finalize_allocation(expr_mpos_25, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                /// @src 62:23241:23276  "keccak256(abi.encode(depositCount))"
                                                fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _79, mload(/** @src 62:23241:23276  "keccak256(abi.encode(depositCount))" */ expr_mpos_25)))
                                            }
                                        }
                                    }
                                    default /// @src 62:13488:14791  "if (policy.module == IntentTypesV2.PolicyModule.Batch) {..."
                                    {
                                        /// @src 62:13557:13706  "if (calls.length < 2) {..."
                                        if /** @src 62:13561:13577  "calls.length < 2" */ lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), /** @src 62:13388:13423  "IntentTypesV2.PolicyModule.Approval" */ 2)
                                        /// @src 62:13557:13706  "if (calls.length < 2) {..."
                                        {
                                            /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                            let _80 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                            /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ shl(224, 0x95e83831))
                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                            _80 := 0
                                            mstore(4, /** @src 62:13606:13660  "ICresnexIntentLockV2.ViolationCode.PolicyModuleFailure" */ 11)
                                            /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:13662:13690  "keccak256(\"batch-too-short\")" */ 0x7d6b2d8f1b423f75a5fa9f51c0be6ea51fd72fc9fe63795d876705fd57dd67f2)
                                            /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                                            revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 68)
                                        }
                                    }
                                }
                                default /// @src 62:13367:14791  "if (policy.module == IntentTypesV2.PolicyModule.Approval) {..."
                                {
                                    /// @src 62:18377:18394  "policy.moduleData"
                                    let expr_offset_107, expr_length_58 := access_calldata_tail_bytes_calldata(_1, add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:18377:18394  "policy.moduleData" */ 164))
                                    /// @src 62:18366:18430  "abi.decode(policy.moduleData, (address, address, uint256, bool))"
                                    let expr_component_75, expr_component_76, expr_component_77, expr_component_78 := abi_decode_address_payablet_address_payablet_uint256t_bool(expr_offset_107, add(expr_offset_107, expr_length_58))
                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                    let _81 := and(/** @src 62:18284:18430  "(address token, address spender, uint256 maximum, bool requireZero) =..." */ expr_component_75, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                    let _82 := and(/** @src 62:18284:18430  "(address token, address spender, uint256 maximum, bool requireZero) =..." */ expr_component_76, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                    /// @src 62:18457:18474  "calls.length != 1"
                                    let _83 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), 1)
                                    /// @src 62:18457:18502  "calls.length != 1 || calls[0].target != token"
                                    let expr_42 := /** @src 62:18457:18474  "calls.length != 1" */ iszero(_83)
                                    /// @src 62:18457:18502  "calls.length != 1 || calls[0].target != token"
                                    if _83
                                    {
                                        expr_42 := /** @src 62:18478:18502  "calls[0].target != token" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:18478:18493  "calls[0].target" */ read_from_calldatat_address(/** @src 62:18478:18486  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))), sub(shl(160, 1), 1)), _81))
                                    }
                                    /// @src 62:18457:18525  "calls.length != 1 || calls[0].target != token || calls[0].value != 0"
                                    let expr_43 := expr_42
                                    if iszero(expr_42)
                                    {
                                        expr_43 := /** @src 62:18506:18525  "calls[0].value != 0" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:18506:18520  "calls[0].value" */ add(/** @src 62:18506:18514  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80)))), 0x20))))
                                    }
                                    /// @src 62:18457:18555  "calls.length != 1 || calls[0].target != token || calls[0].value != 0 || calls[0].data.length != 68"
                                    let expr_44 := expr_43
                                    if iszero(expr_43)
                                    {
                                        /// @src 62:18529:18537  "calls[0]"
                                        let expr_offset_108 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                        /// @src 62:18529:18542  "calls[0].data"
                                        let expr_offset_109, expr_length_59 := access_calldata_tail_bytes_calldata(expr_offset_108, add(expr_offset_108, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                        /// @src 62:18457:18555  "calls.length != 1 || calls[0].target != token || calls[0].value != 0 || calls[0].data.length != 68"
                                        expr_44 := /** @src 62:18529:18555  "calls[0].data.length != 68" */ iszero(eq(expr_length_59, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68))
                                    }
                                    /// @src 62:18457:18619  "calls.length != 1 || calls[0].target != token || calls[0].value != 0 || calls[0].data.length != 68..."
                                    let expr_45 := expr_44
                                    if iszero(expr_44)
                                    {
                                        /// @src 62:18585:18593  "calls[0]"
                                        let expr_offset_110 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                        /// @src 62:18585:18598  "calls[0].data"
                                        let expr_offset_111, expr_length_60 := access_calldata_tail_bytes_calldata(expr_offset_110, add(expr_offset_110, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                        /// @src 62:18575:18599  "_selector(calls[0].data)"
                                        let var_selector_10 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                        /// @src 62:41893:41908  "bytes4 selector"
                                        var_selector_10 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                        /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                        if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_length_60, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4))
                                        /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                        {
                                            /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                                            var_selector_10 := calldataload(expr_offset_111)
                                        }
                                        /// @src 62:18457:18619  "calls.length != 1 || calls[0].target != token || calls[0].value != 0 || calls[0].data.length != 68..."
                                        expr_45 := /** @src 62:18575:18619  "_selector(calls[0].data) != APPROVE_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:18575:18619  "_selector(calls[0].data) != APPROVE_SELECTOR" */ var_selector_10, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:782:805  "IERC20.approve.selector" */ shl(224, 0x095ea7b3)))
                                    }
                                    /// @src 62:18440:18760  "if (..."
                                    if expr_45
                                    {
                                        /// @src 62:18716:18747  "abi.encode(calls.length, token)"
                                        let expr_mpos_26 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                        /// @src 62:18716:18747  "abi.encode(calls.length, token)"
                                        let _84 := add(expr_mpos_26, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                        /// @src 62:18716:18747  "abi.encode(calls.length, token)"
                                        let _85 := sub(abi_encode_uint256_address(_84, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))), /** @src 62:18716:18747  "abi.encode(calls.length, token)" */ _81), expr_mpos_26)
                                        mstore(expr_mpos_26, add(_85, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                        /// @src 62:18716:18747  "abi.encode(calls.length, token)"
                                        finalize_allocation(expr_mpos_26, _85)
                                        /// @src 62:18706:18748  "keccak256(abi.encode(calls.length, token))"
                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _84, mload(/** @src 62:18706:18748  "keccak256(abi.encode(calls.length, token))" */ expr_mpos_26)))
                                    }
                                    /// @src 62:18822:18830  "calls[0]"
                                    let expr_offset_112 := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))))
                                    /// @src 62:18822:18835  "calls[0].data"
                                    let expr_offset_113, expr_length_61 := access_calldata_tail_bytes_calldata(expr_offset_112, add(expr_offset_112, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64))
                                    /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                                    if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_length_61)
                                    {
                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                        revert(0, 0)
                                    }
                                    /// @src 62:18811:18860  "abi.decode(calls[0].data[4:], (address, uint256))"
                                    let expr_component_79, expr_component_80 := abi_decode_address_payablet_uint256(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_offset_113, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4), /** @src 62:18811:18860  "abi.decode(calls[0].data[4:], (address, uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_offset_113, expr_length_61))
                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                    let _86 := and(/** @src 62:18769:18860  "(address actualSpender, uint256 amount) = abi.decode(calls[0].data[4:], (address, uint256))" */ expr_component_79, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                    /// @src 62:18870:19033  "if (actualSpender != spender) {..."
                                    if /** @src 62:18874:18898  "actualSpender != spender" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _86, _82))
                                    /// @src 62:18870:19033  "if (actualSpender != spender) {..."
                                    {
                                        /// @src 62:18986:19020  "abi.encode(actualSpender, spender)"
                                        let expr_mpos_27 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                        /// @src 62:18986:19020  "abi.encode(actualSpender, spender)"
                                        let _87 := add(expr_mpos_27, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                        /// @src 62:18986:19020  "abi.encode(actualSpender, spender)"
                                        let _88 := sub(abi_encode_address_address(_87, _86, _82), expr_mpos_27)
                                        mstore(expr_mpos_27, add(_88, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                        /// @src 62:18986:19020  "abi.encode(actualSpender, spender)"
                                        finalize_allocation(expr_mpos_27, _88)
                                        /// @src 62:18976:19021  "keccak256(abi.encode(actualSpender, spender))"
                                        fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _87, mload(/** @src 62:18976:19021  "keccak256(abi.encode(actualSpender, spender))" */ expr_mpos_27)))
                                    }
                                    /// @src 62:19046:19094  "amount > maximum || (requireZero && amount != 0)"
                                    let expr_46 := /** @src 62:19046:19062  "amount > maximum" */ gt(expr_component_80, expr_component_77)
                                    /// @src 62:19046:19094  "amount > maximum || (requireZero && amount != 0)"
                                    if iszero(expr_46)
                                    {
                                        /// @src 62:19067:19093  "requireZero && amount != 0"
                                        let expr_47 := expr_component_78
                                        if expr_component_78
                                        {
                                            expr_47 := /** @src 62:19082:19093  "amount != 0" */ iszero(iszero(expr_component_80))
                                        }
                                        /// @src 62:19046:19094  "amount > maximum || (requireZero && amount != 0)"
                                        expr_46 := expr_47
                                    }
                                    /// @src 62:19042:19282  "if (amount > maximum || (requireZero && amount != 0)) {..."
                                    if expr_46
                                    {
                                        /// @src 62:19216:19256  "abi.encode(amount, maximum, requireZero)"
                                        let expr_mpos_28 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                        /// @src 62:19216:19256  "abi.encode(amount, maximum, requireZero)"
                                        let _89 := add(expr_mpos_28, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20)
                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                        mstore(_89, expr_component_80)
                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:19216:19256  "abi.encode(amount, maximum, requireZero)" */ expr_mpos_28, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_77)
                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                        mstore(add(/** @src 62:19216:19256  "abi.encode(amount, maximum, requireZero)" */ expr_mpos_28, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96), iszero(iszero(expr_component_78)))
                                        /// @src 62:19216:19256  "abi.encode(amount, maximum, requireZero)"
                                        mstore(expr_mpos_28, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                                        /// @src 62:19216:19256  "abi.encode(amount, maximum, requireZero)"
                                        finalize_allocation(expr_mpos_28, 128)
                                        /// @src 62:19206:19257  "keccak256(abi.encode(amount, maximum, requireZero))"
                                        fun_violate_31665(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _89, mload(/** @src 62:19206:19257  "keccak256(abi.encode(amount, maximum, requireZero))" */ expr_mpos_28)))
                                    }
                                }
                            }
                            default /// @src 62:12871:14791  "if (policy.module == IntentTypesV2.PolicyModule.Swap) {..."
                            {
                                /// @src 62:12972:12989  "policy.moduleData"
                                let _90 := add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset, /** @src 62:12972:12989  "policy.moduleData" */ 164)
                                let expr_offset_114, expr_length_62 := access_calldata_tail_bytes_calldata(_1, _90)
                                /// @src 62:12961:13028  "abi.decode(policy.moduleData, (address, address, address, address))"
                                let expr_component_81, expr_component_82, expr_component_83, expr_component_84 := abi_decode_address_payablet_address_payablet_address_payablet_address_payable(expr_offset_114, add(expr_offset_114, expr_length_62))
                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                let _91 := and(/** @src 62:12939:13028  "(address router,,,) = abi.decode(policy.moduleData, (address, address, address, address))" */ expr_component_81, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                /// @src 62:13042:13059  "bool routerCalled"
                                let var_routerCalled := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                /// @src 62:13042:13059  "bool routerCalled"
                                var_routerCalled := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                /// @src 62:13078:13087  "uint256 i"
                                let var_i_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                /// @src 62:13078:13087  "uint256 i"
                                var_i_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                /// @src 62:13073:13195  "for (uint256 i; i < calls.length; ++i) {..."
                                for { }
                                /** @src 62:13089:13105  "i < calls.length" */ lt(var_i_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(add(4, mload(0x80))))
                                /// @src 62:13078:13087  "uint256 i"
                                {
                                    /// @src 62:13107:13110  "++i"
                                    var_i_3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:13107:13110  "++i" */ var_i_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                                }
                                /// @src 62:13107:13110  "++i"
                                {
                                    /// @src 62:13130:13180  "if (calls[i].target == router) routerCalled = true"
                                    if /** @src 62:13134:13159  "calls[i].target == router" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:13134:13149  "calls[i].target" */ read_from_calldatat_address(/** @src 62:13134:13142  "calls[i]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:13134:13142  "calls[i]" */ var_i_3)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:13134:13159  "calls[i].target == router" */ _91)
                                    /// @src 62:13130:13180  "if (calls[i].target == router) routerCalled = true"
                                    {
                                        /// @src 62:13161:13180  "routerCalled = true"
                                        var_routerCalled := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                                    }
                                }
                                /// @src 62:13208:13351  "if (!routerCalled) {..."
                                if /** @src 62:13212:13225  "!routerCalled" */ iszero(var_routerCalled)
                                /// @src 62:13208:13351  "if (!routerCalled) {..."
                                {
                                    /// @src 62:13317:13334  "policy.moduleData"
                                    let expr_offset_115, expr_length_63 := access_calldata_tail_bytes_calldata(_1, _90)
                                    /// @src 62:13307:13335  "keccak256(policy.moduleData)"
                                    let _mpos_12 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:13307:13335  "keccak256(policy.moduleData)" */ expr_offset_115, expr_length_63, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                                    /// @src 62:13307:13335  "keccak256(policy.moduleData)"
                                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:13307:13335  "keccak256(policy.moduleData)" */ _mpos_12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:13307:13335  "keccak256(policy.moduleData)" */ _mpos_12)))
                                }
                            }
                        }
                        default /// @src 62:12750:14791  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) {..."
                        {
                            /// @src 62:12847:12853  "policy"
                            fun_validateTransfer(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(mload(0x80), 36), calldataload(add(4, mload(0x80))), /** @src 62:12847:12853  "policy" */ _1)
                        }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        return(0, 0)
                    }
                    case 0x9bb29ed7 {
                        if callvalue() { revert(0, 0) }
                        if slt(add(calldatasize(), not(3)), 64) { revert(0, 0) }
                        let offset_1 := calldataload(4)
                        if gt(offset_1, 0xffffffffffffffff) { revert(0, 0) }
                        let _92 := add(4, offset_1)
                        if slt(add(sub(calldatasize(), offset_1), not(3)), 192) { revert(0, 0) }
                        let value1 := abi_decode_address()
                        /// @src 62:1984:2006  "uint256 expectedLength"
                        let var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                        let value_6 := calldataload(_92)
                        let _93 := iszero(lt(value_6, 12))
                        if _93 { revert(0, 0) }
                        _93 := 0
                        /// @src 62:2020:2072  "policy.module == IntentTypesV2.PolicyModule.Transfer"
                        let _94 := iszero(value_6)
                        /// @src 62:2016:3179  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) expectedLength = 192;..."
                        switch /** @src 62:2020:2072  "policy.module == IntentTypesV2.PolicyModule.Transfer" */ _94
                        case /** @src 62:2016:3179  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) expectedLength = 192;..." */ 0 {
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            _93 := 0
                            _93 := 0
                            /// @src 62:2109:3179  "if (policy.module == IntentTypesV2.PolicyModule.Swap) expectedLength = 128;..."
                            switch /** @src 62:2113:2161  "policy.module == IntentTypesV2.PolicyModule.Swap" */ eq(value_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                            case /** @src 62:2109:3179  "if (policy.module == IntentTypesV2.PolicyModule.Swap) expectedLength = 128;..." */ 0 {
                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                _93 := 0
                                _93 := 0
                                /// @src 62:2198:3179  "if (policy.module == IntentTypesV2.PolicyModule.Approval) expectedLength = 128;..."
                                switch /** @src 62:2202:2254  "policy.module == IntentTypesV2.PolicyModule.Approval" */ eq(value_6, /** @src 62:2219:2254  "IntentTypesV2.PolicyModule.Approval" */ 2)
                                case /** @src 62:2198:3179  "if (policy.module == IntentTypesV2.PolicyModule.Approval) expectedLength = 128;..." */ 0 {
                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                    _93 := 0
                                    _93 := 0
                                    /// @src 62:2291:3179  "if (policy.module == IntentTypesV2.PolicyModule.Batch) expectedLength = 0;..."
                                    switch /** @src 62:2295:2344  "policy.module == IntentTypesV2.PolicyModule.Batch" */ eq(value_6, /** @src 62:2312:2344  "IntentTypesV2.PolicyModule.Batch" */ 3)
                                    case /** @src 62:2291:3179  "if (policy.module == IntentTypesV2.PolicyModule.Batch) expectedLength = 0;..." */ 0 {
                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                        _93 := 0
                                        _93 := 0
                                        /// @src 62:2379:3179  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) expectedLength = 192;..."
                                        switch /** @src 62:2383:2438  "policy.module == IntentTypesV2.PolicyModule.DeFiDeposit" */ eq(value_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4)
                                        case /** @src 62:2379:3179  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) expectedLength = 192;..." */ 0 {
                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                            _93 := 0
                                            _93 := 0
                                            /// @src 62:2475:3179  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) expectedLength = 160;..."
                                            switch /** @src 62:2479:2537  "policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal" */ eq(value_6, /** @src 62:2496:2537  "IntentTypesV2.PolicyModule.DeFiWithdrawal" */ 5)
                                            case /** @src 62:2475:3179  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) expectedLength = 160;..." */ 0 {
                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                _93 := 0
                                                _93 := 0
                                                /// @src 62:2574:3179  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) expectedLength = 160;..."
                                                switch /** @src 62:2578:2636  "policy.module == IntentTypesV2.PolicyModule.YieldRebalance" */ eq(value_6, /** @src 62:2595:2636  "IntentTypesV2.PolicyModule.YieldRebalance" */ 6)
                                                case /** @src 62:2574:3179  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) expectedLength = 160;..." */ 0 {
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    _93 := 0
                                                    _93 := 0
                                                    /// @src 62:2673:3179  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) expectedLength = 224;..."
                                                    switch /** @src 62:2677:2736  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment" */ eq(value_6, /** @src 62:2694:2736  "IntentTypesV2.PolicyModule.TreasuryPayment" */ 7)
                                                    case /** @src 62:2673:3179  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) expectedLength = 224;..." */ 0 {
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        _93 := 0
                                                        _93 := 0
                                                        /// @src 62:2773:3179  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) expectedLength = 224;..."
                                                        switch /** @src 62:2777:2828  "policy.module == IntentTypesV2.PolicyModule.Payroll" */ eq(value_6, /** @src 62:2794:2828  "IntentTypesV2.PolicyModule.Payroll" */ 8)
                                                        case /** @src 62:2773:3179  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) expectedLength = 224;..." */ 0 {
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            _93 := 0
                                                            _93 := 0
                                                            /// @src 62:2865:3179  "if (policy.module == IntentTypesV2.PolicyModule.Subscription) expectedLength = 256;..."
                                                            switch /** @src 62:2869:2925  "policy.module == IntentTypesV2.PolicyModule.Subscription" */ eq(value_6, /** @src 62:2886:2925  "IntentTypesV2.PolicyModule.Subscription" */ 9)
                                                            case /** @src 62:2865:3179  "if (policy.module == IntentTypesV2.PolicyModule.Subscription) expectedLength = 256;..." */ 0 {
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                _93 := 0
                                                                _93 := 0
                                                                /// @src 62:2962:3179  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) expectedLength = 384;..."
                                                                switch /** @src 62:2966:3021  "policy.module == IntentTypesV2.PolicyModule.NftPurchase" */ eq(value_6, /** @src 62:2983:3021  "IntentTypesV2.PolicyModule.NftPurchase" */ 10)
                                                                case /** @src 62:2962:3179  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) expectedLength = 384;..." */ 0 {
                                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                    _93 := 0
                                                                    _93 := 0
                                                                    /// @src 62:3058:3179  "if (policy.module == IntentTypesV2.PolicyModule.Administration) expectedLength = 224;..."
                                                                    switch /** @src 62:3062:3120  "policy.module == IntentTypesV2.PolicyModule.Administration" */ eq(value_6, /** @src 62:3079:3120  "IntentTypesV2.PolicyModule.Administration" */ 11)
                                                                    case /** @src 62:3058:3179  "if (policy.module == IntentTypesV2.PolicyModule.Administration) expectedLength = 224;..." */ 0 {
                                                                        /// @src 62:3164:3179  "InvalidPolicy()"
                                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                                    }
                                                                    default /// @src 62:3058:3179  "if (policy.module == IntentTypesV2.PolicyModule.Administration) expectedLength = 224;..."
                                                                    {
                                                                        /// @src 62:3122:3142  "expectedLength = 224"
                                                                        var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 224
                                                                    }
                                                                }
                                                                default /// @src 62:2962:3179  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) expectedLength = 384;..."
                                                                {
                                                                    /// @src 62:3023:3043  "expectedLength = 384"
                                                                    var_expectedLength := /** @src 62:3040:3043  "384" */ 0x0180
                                                                }
                                                            }
                                                            default /// @src 62:2865:3179  "if (policy.module == IntentTypesV2.PolicyModule.Subscription) expectedLength = 256;..."
                                                            {
                                                                /// @src 62:2927:2947  "expectedLength = 256"
                                                                var_expectedLength := /** @src 62:2944:2947  "256" */ 0x0100
                                                            }
                                                        }
                                                        default /// @src 62:2773:3179  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) expectedLength = 224;..."
                                                        {
                                                            /// @src 62:2830:2850  "expectedLength = 224"
                                                            var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 224
                                                        }
                                                    }
                                                    default /// @src 62:2673:3179  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) expectedLength = 224;..."
                                                    {
                                                        /// @src 62:2738:2758  "expectedLength = 224"
                                                        var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 224
                                                    }
                                                }
                                                default /// @src 62:2574:3179  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) expectedLength = 160;..."
                                                {
                                                    /// @src 62:2638:2658  "expectedLength = 160"
                                                    var_expectedLength := /** @src 62:2655:2658  "160" */ 0xa0
                                                }
                                            }
                                            default /// @src 62:2475:3179  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) expectedLength = 160;..."
                                            {
                                                /// @src 62:2539:2559  "expectedLength = 160"
                                                var_expectedLength := /** @src 62:2556:2559  "160" */ 0xa0
                                            }
                                        }
                                        default /// @src 62:2379:3179  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) expectedLength = 192;..."
                                        {
                                            /// @src 62:2440:2460  "expectedLength = 192"
                                            var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 192
                                        }
                                    }
                                    default /// @src 62:2291:3179  "if (policy.module == IntentTypesV2.PolicyModule.Batch) expectedLength = 0;..."
                                    {
                                        /// @src 62:2346:2364  "expectedLength = 0"
                                        var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                    }
                                }
                                default /// @src 62:2198:3179  "if (policy.module == IntentTypesV2.PolicyModule.Approval) expectedLength = 128;..."
                                {
                                    /// @src 62:2256:2276  "expectedLength = 128"
                                    var_expectedLength := /** @src 62:2273:2276  "128" */ 0x80
                                }
                            }
                            default /// @src 62:2109:3179  "if (policy.module == IntentTypesV2.PolicyModule.Swap) expectedLength = 128;..."
                            {
                                /// @src 62:2163:2183  "expectedLength = 128"
                                var_expectedLength := /** @src 62:2180:2183  "128" */ 0x80
                            }
                        }
                        default /// @src 62:2016:3179  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) expectedLength = 192;..."
                        {
                            /// @src 62:2074:2094  "expectedLength = 192"
                            var_expectedLength := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 192
                        }
                        /// @src 62:3193:3210  "policy.moduleData"
                        let _95 := add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset_1, /** @src 62:3193:3210  "policy.moduleData" */ 164)
                        let expr_offset_116, expr_length_64 := access_calldata_tail_bytes_calldata(_92, _95)
                        /// @src 62:3189:3259  "if (policy.moduleData.length != expectedLength) revert InvalidPolicy()"
                        if /** @src 62:3193:3235  "policy.moduleData.length != expectedLength" */ iszero(eq(expr_length_64, var_expectedLength))
                        /// @src 62:3189:3259  "if (policy.moduleData.length != expectedLength) revert InvalidPolicy()"
                        {
                            /// @src 62:3244:3259  "InvalidPolicy()"
                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                            /// @src 62:3244:3259  "InvalidPolicy()"
                            revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                        }
                        /// @src 62:3275:3284  "uint256 i"
                        let var_i_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                        /// @src 62:3275:3284  "uint256 i"
                        var_i_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                        /// @src 62:3290:3303  "policy.assets"
                        let _96 := add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset_1, 36)
                        /// @src 62:3270:3482  "for (uint256 i; i < policy.assets.length; ++i) {..."
                        for { }
                        /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:3275:3284  "uint256 i"
                        {
                            /// @src 62:3312:3315  "++i"
                            var_i_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:3312:3315  "++i" */ var_i_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                        }
                        /// @src 62:3312:3315  "++i"
                        {
                            /// @src 62:3290:3303  "policy.assets"
                            let expr_offset_117, expr_length_65 := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(_92, _96)
                            /// @src 62:3286:3310  "i < policy.assets.length"
                            if iszero(lt(var_i_4, /** @src 62:3290:3310  "policy.assets.length" */ expr_length_65))
                            /// @src 62:3286:3310  "i < policy.assets.length"
                            { break }
                            /// @src 62:3335:3348  "policy.assets"
                            let expr_offset_118, expr_length_66 := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(_92, _96)
                            /// @src 62:3335:3415  "policy.assets[i].token == address(0) || policy.assets[i].recipient == address(0)"
                            let expr_48 := /** @src 62:3335:3371  "policy.assets[i].token == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:3335:3357  "policy.assets[i].token" */ read_from_calldatat_address(/** @src 62:3335:3351  "policy.assets[i]" */ calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_offset_118, expr_length_66, var_i_4)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                            /// @src 62:3335:3415  "policy.assets[i].token == address(0) || policy.assets[i].recipient == address(0)"
                            if iszero(expr_48)
                            {
                                /// @src 62:3375:3388  "policy.assets"
                                let expr_offset_119, expr_length_67 := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(_92, _96)
                                /// @src 62:3335:3415  "policy.assets[i].token == address(0) || policy.assets[i].recipient == address(0)"
                                expr_48 := /** @src 62:3375:3415  "policy.assets[i].recipient == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:3375:3401  "policy.assets[i].recipient" */ read_from_calldatat_address(add(/** @src 62:3375:3391  "policy.assets[i]" */ calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_offset_119, expr_length_67, var_i_4), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)), sub(shl(160, 1), 1)))
                            }
                            /// @src 62:3331:3472  "if (policy.assets[i].token == address(0) || policy.assets[i].recipient == address(0)) {..."
                            if expr_48
                            {
                                /// @src 62:3442:3457  "InvalidPolicy()"
                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                /// @src 62:3442:3457  "InvalidPolicy()"
                                revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                            }
                        }
                        /// @src 62:3496:3505  "uint256 i"
                        let var_i_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                        /// @src 62:3496:3505  "uint256 i"
                        var_i_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                        /// @src 62:3511:3528  "policy.allowances"
                        let _97 := add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset_1, /** @src 62:3511:3528  "policy.allowances" */ 68)
                        /// @src 62:3491:3713  "for (uint256 i; i < policy.allowances.length; ++i) {..."
                        for { }
                        /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:3496:3505  "uint256 i"
                        {
                            /// @src 62:3537:3540  "++i"
                            var_i_5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:3537:3540  "++i" */ var_i_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                        }
                        /// @src 62:3537:3540  "++i"
                        {
                            /// @src 62:3511:3528  "policy.allowances"
                            let expr_offset_120, expr_length_68 := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(_92, _97)
                            /// @src 62:3507:3535  "i < policy.allowances.length"
                            if iszero(lt(var_i_5, /** @src 62:3511:3535  "policy.allowances.length" */ expr_length_68))
                            /// @src 62:3507:3535  "i < policy.allowances.length"
                            { break }
                            /// @src 62:3560:3577  "policy.allowances"
                            let expr_offset_121, expr_length_69 := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(_92, _97)
                            /// @src 62:3560:3646  "policy.allowances[i].token == address(0) || policy.allowances[i].spender == address(0)"
                            let expr_49 := /** @src 62:3560:3600  "policy.allowances[i].token == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:3560:3586  "policy.allowances[i].token" */ read_from_calldatat_address(/** @src 62:3560:3580  "policy.allowances[i]" */ calldata_array_index_access_struct_AllowanceConstraint_calldata_dyn_calldata(expr_offset_121, expr_length_69, var_i_5)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                            /// @src 62:3560:3646  "policy.allowances[i].token == address(0) || policy.allowances[i].spender == address(0)"
                            if iszero(expr_49)
                            {
                                /// @src 62:3604:3621  "policy.allowances"
                                let expr_offset_122, expr_length_70 := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(_92, _97)
                                /// @src 62:3560:3646  "policy.allowances[i].token == address(0) || policy.allowances[i].spender == address(0)"
                                expr_49 := /** @src 62:3604:3646  "policy.allowances[i].spender == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:3604:3632  "policy.allowances[i].spender" */ read_from_calldatat_address(add(/** @src 62:3604:3624  "policy.allowances[i]" */ calldata_array_index_access_struct_AllowanceConstraint_calldata_dyn_calldata(expr_offset_122, expr_length_70, var_i_5), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)), sub(shl(160, 1), 1)))
                            }
                            /// @src 62:3556:3703  "if (policy.allowances[i].token == address(0) || policy.allowances[i].spender == address(0)) {..."
                            if expr_49
                            {
                                /// @src 62:3673:3688  "InvalidPolicy()"
                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                /// @src 62:3673:3688  "InvalidPolicy()"
                                revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                            }
                        }
                        if _93 { revert(0, 0) }
                        _93 := 0
                        /// @src 62:3723:10732  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) {..."
                        switch /** @src 62:3727:3779  "policy.module == IntentTypesV2.PolicyModule.Transfer" */ _94
                        case /** @src 62:3723:10732  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) {..." */ 0 {
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            _93 := 0
                            _93 := 0
                            /// @src 62:4507:10732  "if (policy.module == IntentTypesV2.PolicyModule.Swap) {..."
                            switch /** @src 62:4511:4559  "policy.module == IntentTypesV2.PolicyModule.Swap" */ eq(value_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                            case /** @src 62:4507:10732  "if (policy.module == IntentTypesV2.PolicyModule.Swap) {..." */ 0 {
                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                _93 := 0
                                _93 := 0
                                /// @src 62:5007:10732  "if (policy.module == IntentTypesV2.PolicyModule.Approval) {..."
                                switch /** @src 62:5011:5063  "policy.module == IntentTypesV2.PolicyModule.Approval" */ eq(value_6, /** @src 62:5028:5063  "IntentTypesV2.PolicyModule.Approval" */ 2)
                                case /** @src 62:5007:10732  "if (policy.module == IntentTypesV2.PolicyModule.Approval) {..." */ 0 {
                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                    _93 := 0
                                    _93 := 0
                                    /// @src 62:5451:10732  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) {..."
                                    switch /** @src 62:5455:5510  "policy.module == IntentTypesV2.PolicyModule.DeFiDeposit" */ eq(value_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 4)
                                    case /** @src 62:5451:10732  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) {..." */ 0 {
                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                        _93 := 0
                                        _93 := 0
                                        /// @src 62:6235:10732  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) {..."
                                        switch /** @src 62:6239:6297  "policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal" */ eq(value_6, /** @src 62:6256:6297  "IntentTypesV2.PolicyModule.DeFiWithdrawal" */ 5)
                                        case /** @src 62:6235:10732  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) {..." */ 0 {
                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                            _93 := 0
                                            _93 := 0
                                            /// @src 62:6817:10732  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..."
                                            switch /** @src 62:6821:6879  "policy.module == IntentTypesV2.PolicyModule.YieldRebalance" */ eq(value_6, /** @src 62:6838:6879  "IntentTypesV2.PolicyModule.YieldRebalance" */ 6)
                                            case /** @src 62:6817:10732  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..." */ 0 {
                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                _93 := 0
                                                _93 := 0
                                                /// @src 62:7589:10732  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) {..."
                                                switch /** @src 62:7593:7652  "policy.module == IntentTypesV2.PolicyModule.TreasuryPayment" */ eq(value_6, /** @src 62:7610:7652  "IntentTypesV2.PolicyModule.TreasuryPayment" */ 7)
                                                case /** @src 62:7589:10732  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) {..." */ 0 {
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    _93 := 0
                                                    _93 := 0
                                                    /// @src 62:8441:10732  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) {..."
                                                    switch /** @src 62:8445:8496  "policy.module == IntentTypesV2.PolicyModule.Payroll" */ eq(value_6, /** @src 62:8462:8496  "IntentTypesV2.PolicyModule.Payroll" */ 8)
                                                    case /** @src 62:8441:10732  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) {..." */ 0 {
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        _93 := 0
                                                        _93 := 0
                                                        /// @src 62:8978:10732  "if (policy.module == IntentTypesV2.PolicyModule.Subscription) {..."
                                                        switch /** @src 62:8982:9038  "policy.module == IntentTypesV2.PolicyModule.Subscription" */ eq(value_6, /** @src 62:8999:9038  "IntentTypesV2.PolicyModule.Subscription" */ 9)
                                                        case /** @src 62:8978:10732  "if (policy.module == IntentTypesV2.PolicyModule.Subscription) {..." */ 0 {
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            _93 := 0
                                                            _93 := 0
                                                            /// @src 62:9724:10732  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) {..."
                                                            switch /** @src 62:9728:9783  "policy.module == IntentTypesV2.PolicyModule.NftPurchase" */ eq(value_6, /** @src 62:9745:9783  "IntentTypesV2.PolicyModule.NftPurchase" */ 10)
                                                            case /** @src 62:9724:10732  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) {..." */ 0 {
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                _93 := 0
                                                                _93 := 0
                                                                /// @src 62:9904:10732  "if (policy.module == IntentTypesV2.PolicyModule.Administration) {..."
                                                                if /** @src 62:9908:9966  "policy.module == IntentTypesV2.PolicyModule.Administration" */ eq(value_6, /** @src 62:9925:9966  "IntentTypesV2.PolicyModule.Administration" */ 11)
                                                                /// @src 62:9904:10732  "if (policy.module == IntentTypesV2.PolicyModule.Administration) {..."
                                                                {
                                                                    /// @src 62:10247:10264  "policy.moduleData"
                                                                    let expr_offset_123, expr_length_71 := access_calldata_tail_bytes_calldata(_92, _95)
                                                                    /// @src 62:10236:10328  "abi.decode(policy.moduleData, (address, bytes4, uint256, uint256, address, bytes32, uint48))"
                                                                    let expr_component_85, expr_component_86, expr_component_87, expr_component_88, expr_component_89, expr_component_90, expr_component_91 := abi_decode_address_payablet_bytes4t_uint256t_uint256t_address_payablet_bytes32t_uint48(expr_offset_123, add(expr_offset_123, expr_length_71))
                                                                    /// @src 62:10387:10428  "target == address(0) || minimum > maximum"
                                                                    let expr_50 := /** @src 62:10387:10407  "target == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:9982:10328  "(..." */ expr_component_85, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                    /// @src 62:10387:10428  "target == address(0) || minimum > maximum"
                                                                    if iszero(expr_50)
                                                                    {
                                                                        expr_50 := /** @src 62:10411:10428  "minimum > maximum" */ gt(expr_component_87, expr_component_88)
                                                                    }
                                                                    /// @src 62:10387:10464  "target == address(0) || minimum > maximum || !_allowedAdminSelector(selector)"
                                                                    let expr_51 := expr_50
                                                                    if iszero(expr_50)
                                                                    {
                                                                        /// @src 62:37504:37538  "selector == SET_PARAMETER_SELECTOR"
                                                                        let _98 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:37504:37538  "selector == SET_PARAMETER_SELECTOR" */ expr_component_86, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff))
                                                                        /// @src 62:37504:37583  "selector == SET_PARAMETER_SELECTOR || selector == SET_APPROVED_ADDRESS_SELECTOR"
                                                                        let expr_52 := /** @src 62:37504:37538  "selector == SET_PARAMETER_SELECTOR" */ eq(_98, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(225, 0x68c090d3))
                                                                        /// @src 62:37504:37583  "selector == SET_PARAMETER_SELECTOR || selector == SET_APPROVED_ADDRESS_SELECTOR"
                                                                        if iszero(expr_52)
                                                                        {
                                                                            expr_52 := /** @src 62:37542:37583  "selector == SET_APPROVED_ADDRESS_SELECTOR" */ eq(_98, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x9c5bbc89))
                                                                        }
                                                                        /// @src 62:37504:37630  "selector == SET_PARAMETER_SELECTOR || selector == SET_APPROVED_ADDRESS_SELECTOR..."
                                                                        let expr_53 := expr_52
                                                                        if iszero(expr_52)
                                                                        {
                                                                            expr_53 := /** @src 62:37599:37630  "selector == SET_PAUSED_SELECTOR" */ eq(_98, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(226, 0x05b0e2cf))
                                                                        }
                                                                        /// @src 62:37504:37665  "selector == SET_PARAMETER_SELECTOR || selector == SET_APPROVED_ADDRESS_SELECTOR..."
                                                                        let expr_54 := expr_53
                                                                        if iszero(expr_53)
                                                                        {
                                                                            expr_54 := /** @src 62:37634:37665  "selector == GRANT_ROLE_SELECTOR" */ eq(_98, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x2f2ff15d))
                                                                        }
                                                                        /// @src 62:37504:37720  "selector == SET_PARAMETER_SELECTOR || selector == SET_APPROVED_ADDRESS_SELECTOR..."
                                                                        let expr_55 := expr_54
                                                                        if iszero(expr_54)
                                                                        {
                                                                            expr_55 := /** @src 62:37681:37720  "selector == SET_TREASURY_LIMIT_SELECTOR" */ eq(_98, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x887e7acf))
                                                                        }
                                                                        /// @src 62:10387:10464  "target == address(0) || minimum > maximum || !_allowedAdminSelector(selector)"
                                                                        expr_51 := /** @src 62:10432:10464  "!_allowedAdminSelector(selector)" */ iszero(/** @src 62:10433:10464  "_allowedAdminSelector(selector)" */ expr_55)
                                                                    }
                                                                    /// @src 62:10387:10625  "target == address(0) || minimum > maximum || !_allowedAdminSelector(selector)..."
                                                                    let expr_56 := expr_51
                                                                    if iszero(expr_51)
                                                                    {
                                                                        /// @src 62:10490:10531  "selector == SET_APPROVED_ADDRESS_SELECTOR"
                                                                        let _99 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:10490:10531  "selector == SET_APPROVED_ADDRESS_SELECTOR" */ expr_component_86, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff))
                                                                        /// @src 62:10490:10566  "selector == SET_APPROVED_ADDRESS_SELECTOR || selector == GRANT_ROLE_SELECTOR"
                                                                        let expr_57 := /** @src 62:10490:10531  "selector == SET_APPROVED_ADDRESS_SELECTOR" */ eq(_99, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x9c5bbc89))
                                                                        /// @src 62:10490:10566  "selector == SET_APPROVED_ADDRESS_SELECTOR || selector == GRANT_ROLE_SELECTOR"
                                                                        if iszero(expr_57)
                                                                        {
                                                                            expr_57 := /** @src 62:10535:10566  "selector == GRANT_ROLE_SELECTOR" */ eq(_99, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x2f2ff15d))
                                                                        }
                                                                        /// @src 62:10489:10624  "(selector == SET_APPROVED_ADDRESS_SELECTOR || selector == GRANT_ROLE_SELECTOR)..."
                                                                        let expr_58 := expr_57
                                                                        if expr_57
                                                                        {
                                                                            expr_58 := /** @src 62:10595:10624  "approvedAddress == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:9982:10328  "(..." */ expr_component_89, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                        }
                                                                        /// @src 62:10387:10625  "target == address(0) || minimum > maximum || !_allowedAdminSelector(selector)..."
                                                                        expr_56 := expr_58
                                                                    }
                                                                    /// @src 62:10387:10684  "target == address(0) || minimum > maximum || !_allowedAdminSelector(selector)..."
                                                                    let expr_59 := expr_56
                                                                    if iszero(expr_56)
                                                                    {
                                                                        /// @src 62:10630:10683  "selector == GRANT_ROLE_SELECTOR && role == bytes32(0)"
                                                                        let expr_60 := /** @src 62:10630:10661  "selector == GRANT_ROLE_SELECTOR" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:10630:10661  "selector == GRANT_ROLE_SELECTOR" */ expr_component_86, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), shl(224, 0x2f2ff15d))
                                                                        /// @src 62:10630:10683  "selector == GRANT_ROLE_SELECTOR && role == bytes32(0)"
                                                                        if expr_60
                                                                        {
                                                                            expr_60 := /** @src 62:10665:10683  "role == bytes32(0)" */ iszero(expr_component_90)
                                                                        }
                                                                        /// @src 62:10387:10684  "target == address(0) || minimum > maximum || !_allowedAdminSelector(selector)..."
                                                                        expr_59 := expr_60
                                                                    }
                                                                    /// @src 62:10366:10721  "if (..."
                                                                    if expr_59
                                                                    {
                                                                        /// @src 62:10706:10721  "InvalidPolicy()"
                                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                                        /// @src 62:10706:10721  "InvalidPolicy()"
                                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                                    }
                                                                }
                                                            }
                                                            default /// @src 62:9724:10732  "if (policy.module == IntentTypesV2.PolicyModule.NftPurchase) {..."
                                                            {
                                                                /// @src 62:11140:11157  "policy.moduleData"
                                                                let expr_offset_124, expr_length_72 := access_calldata_tail_bytes_calldata(_92, _95)
                                                                /// @src 62:11116:11284  "abi.decode(..."
                                                                let expr_component_92, expr_component_93, expr_component_94, expr_component_95, expr_component_96, expr_component_97, expr_component_98, expr_component_99, expr_component_100, expr_component_101, expr_component_102, expr_component_103 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_address_payablet_uint256t_address_payablet_uint256t_uint8t_address_payablet_uint256t_bool(expr_offset_124, add(expr_offset_124, expr_length_72))
                                                                /// @src 62:11311:11364  "marketplace == address(0) || collection == address(0)"
                                                                let expr_61 := /** @src 62:11311:11336  "marketplace == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:10840:11284  "(..." */ expr_component_92, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                /// @src 62:11311:11364  "marketplace == address(0) || collection == address(0)"
                                                                if iszero(expr_61)
                                                                {
                                                                    expr_61 := /** @src 62:11340:11364  "collection == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:10840:11284  "(..." */ expr_component_93, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                }
                                                                /// @src 62:11311:11391  "marketplace == address(0) || collection == address(0) || recipient == address(0)"
                                                                let expr_62 := expr_61
                                                                if iszero(expr_61)
                                                                {
                                                                    expr_62 := /** @src 62:11368:11391  "recipient == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:10840:11284  "(..." */ expr_component_98, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                                }
                                                                /// @src 62:11311:11407  "marketplace == address(0) || collection == address(0) || recipient == address(0) || standard < 1"
                                                                let expr_63 := expr_62
                                                                if iszero(expr_62)
                                                                {
                                                                    expr_63 := /** @src 62:11395:11407  "standard < 1" */ lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:11395:11407  "standard < 1" */ expr_component_100, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xff), 1)
                                                                }
                                                                /// @src 62:11311:11439  "marketplace == address(0) || collection == address(0) || recipient == address(0) || standard < 1..."
                                                                let expr_64 := expr_63
                                                                if iszero(expr_63)
                                                                {
                                                                    expr_64 := /** @src 62:11427:11439  "standard > 2" */ gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:11427:11439  "standard > 2" */ expr_component_100, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xff), /** @src 62:5028:5063  "IntentTypesV2.PolicyModule.Approval" */ 2)
                                                                }
                                                                /// @src 62:11311:11459  "marketplace == address(0) || collection == address(0) || recipient == address(0) || standard < 1..."
                                                                let expr_65 := expr_64
                                                                if iszero(expr_64)
                                                                {
                                                                    expr_65 := /** @src 62:11443:11459  "minQuantity == 0" */ iszero(expr_component_99)
                                                                }
                                                                /// @src 62:11311:11551  "marketplace == address(0) || collection == address(0) || recipient == address(0) || standard < 1..."
                                                                let expr_66 := expr_65
                                                                if iszero(expr_65)
                                                                {
                                                                    /// @src 62:11480:11550  "requireExactToken && tokenCommitment != keccak256(abi.encode(tokenId))"
                                                                    let expr_67 := expr_component_103
                                                                    if expr_component_103
                                                                    {
                                                                        /// @src 62:11530:11549  "abi.encode(tokenId)"
                                                                        let expr_mpos_29 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                                        /// @src 62:11530:11549  "abi.encode(tokenId)"
                                                                        let _100 := add(expr_mpos_29, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                                        mstore(_100, expr_component_94)
                                                                        /// @src 62:11530:11549  "abi.encode(tokenId)"
                                                                        mstore(expr_mpos_29, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                                                                        /// @src 62:11530:11549  "abi.encode(tokenId)"
                                                                        finalize_allocation(expr_mpos_29, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                                                                        /// @src 62:11480:11550  "requireExactToken && tokenCommitment != keccak256(abi.encode(tokenId))"
                                                                        expr_67 := /** @src 62:11501:11550  "tokenCommitment != keccak256(abi.encode(tokenId))" */ iszero(eq(expr_component_95, /** @src 62:11520:11550  "keccak256(abi.encode(tokenId))" */ keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _100, mload(/** @src 62:11520:11550  "keccak256(abi.encode(tokenId))" */ expr_mpos_29))))
                                                                    }
                                                                    /// @src 62:11311:11551  "marketplace == address(0) || collection == address(0) || recipient == address(0) || standard < 1..."
                                                                    expr_66 := expr_67
                                                                }
                                                                /// @src 62:11294:11584  "if (..."
                                                                if expr_66
                                                                {
                                                                    /// @src 62:11569:11584  "InvalidPolicy()"
                                                                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                                    /// @src 62:11569:11584  "InvalidPolicy()"
                                                                    revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                                }
                                                                /// @src 62:11928:11945  "policy.moduleData"
                                                                let expr_offset_125, expr_length_73 := access_calldata_tail_bytes_calldata(_92, _95)
                                                                /// @src 62:11904:12072  "abi.decode(..."
                                                                let expr_component_104, expr_component_105, expr_component_106, expr_component_107, expr_component_108, expr_component_109, expr_component_110, expr_component_111, expr_component_112, expr_component_113, expr_component_114, expr_component_115 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_address_payablet_uint256t_address_payablet_uint256t_uint8t_address_payablet_uint256t_bool(expr_offset_125, add(expr_offset_125, expr_length_73))
                                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                                let _101 := and(/** @src 62:11709:12072  "(..." */ expr_component_104, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                let _102 := and(/** @src 62:11709:12072  "(..." */ expr_component_108, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                let _103 := and(/** @src 62:11709:12072  "(..." */ expr_component_113, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                                /// @src 62:12082:12560  "if (paymentToken == address(0)) {..."
                                                                switch /** @src 62:12086:12112  "paymentToken == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _102)
                                                                case /** @src 62:12082:12560  "if (paymentToken == address(0)) {..." */ 0 {
                                                                    /// @src 62:12324:12354  "approvalSpender != marketplace"
                                                                    let _104 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _103, _101)
                                                                    /// @src 62:12324:12414  "approvalSpender != marketplace || !_hasAsset(policy, paymentToken, maxPayment, account, 0)"
                                                                    let expr_68 := /** @src 62:12324:12354  "approvalSpender != marketplace" */ iszero(_104)
                                                                    /// @src 62:12324:12414  "approvalSpender != marketplace || !_hasAsset(policy, paymentToken, maxPayment, account, 0)"
                                                                    if _104
                                                                    {
                                                                        expr_68 := /** @src 62:12358:12414  "!_hasAsset(policy, paymentToken, maxPayment, account, 0)" */ iszero(/** @src 62:12359:12414  "_hasAsset(policy, paymentToken, maxPayment, account, 0)" */ fun_hasAsset_31712(_92, _102, expr_component_109, value1))
                                                                    }
                                                                    /// @src 62:12324:12502  "approvalSpender != marketplace || !_hasAsset(policy, paymentToken, maxPayment, account, 0)..."
                                                                    let expr_69 := expr_68
                                                                    if iszero(expr_68)
                                                                    {
                                                                        expr_69 := /** @src 62:12434:12502  "!_hasAllowance(policy, paymentToken, marketplace, maxFinalAllowance)" */ iszero(/** @src 62:12435:12502  "_hasAllowance(policy, paymentToken, marketplace, maxFinalAllowance)" */ fun_hasAllowance(_92, _102, _101, expr_component_114))
                                                                    }
                                                                    /// @src 62:12307:12560  "if (..."
                                                                    if expr_69
                                                                    {
                                                                        /// @src 62:12534:12549  "InvalidPolicy()"
                                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                                        /// @src 62:12534:12549  "InvalidPolicy()"
                                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                                    }
                                                                }
                                                                default /// @src 62:12082:12560  "if (paymentToken == address(0)) {..."
                                                                {
                                                                    /// @src 62:12149:12178  "approvalSpender != address(0)"
                                                                    let _105 := iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _103)
                                                                    /// @src 62:12149:12204  "approvalSpender != address(0) || maxFinalAllowance != 0"
                                                                    let expr_70 := /** @src 62:12149:12178  "approvalSpender != address(0)" */ iszero(_105)
                                                                    /// @src 62:12149:12204  "approvalSpender != address(0) || maxFinalAllowance != 0"
                                                                    if _105
                                                                    {
                                                                        expr_70 := /** @src 62:12182:12204  "maxFinalAllowance != 0" */ iszero(iszero(expr_component_114))
                                                                    }
                                                                    /// @src 62:12149:12253  "approvalSpender != address(0) || maxFinalAllowance != 0 || policy.nativeConstraint.maxSpend > maxPayment"
                                                                    let expr_71 := expr_70
                                                                    if iszero(expr_70)
                                                                    {
                                                                        expr_71 := /** @src 62:12208:12253  "policy.nativeConstraint.maxSpend > maxPayment" */ gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:12208:12231  "policy.nativeConstraint" */ add(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ offset_1, /** @src 62:12208:12231  "policy.nativeConstraint" */ 100)), /** @src 62:12208:12253  "policy.nativeConstraint.maxSpend > maxPayment" */ expr_component_109)
                                                                    }
                                                                    /// @src 62:12128:12290  "if (..."
                                                                    if expr_71
                                                                    {
                                                                        /// @src 62:12275:12290  "InvalidPolicy()"
                                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                                        /// @src 62:12275:12290  "InvalidPolicy()"
                                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                                    }
                                                                }
                                                            }
                                                        }
                                                        default /// @src 62:8978:10732  "if (policy.module == IntentTypesV2.PolicyModule.Subscription) {..."
                                                        {
                                                            /// @src 62:9347:9364  "policy.moduleData"
                                                            let expr_offset_126, expr_length_74 := access_calldata_tail_bytes_calldata(_92, _95)
                                                            /// @src 62:9336:9435  "abi.decode(policy.moduleData, (bytes32, address, address, uint256, uint48, uint48, uint48, uint32))"
                                                            let expr_component_116, expr_component_117, expr_component_118, expr_component_119, expr_component_120, expr_component_121, expr_component_122, expr_component_123 := abi_decode_bytes32t_address_payablet_address_payablet_uint256t_uint48t_uint48t_uint48t_uint32(expr_offset_126, add(expr_offset_126, expr_length_74))
                                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                            let _106 := and(/** @src 62:9054:9435  "(..." */ expr_component_117, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            let _107 := and(/** @src 62:9054:9435  "(..." */ expr_component_118, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                            /// @src 62:9470:9521  "subscriptionId == bytes32(0) || asset == address(0)"
                                                            let expr_72 := /** @src 62:9470:9498  "subscriptionId == bytes32(0)" */ iszero(expr_component_116)
                                                            /// @src 62:9470:9521  "subscriptionId == bytes32(0) || asset == address(0)"
                                                            if iszero(expr_72)
                                                            {
                                                                expr_72 := /** @src 62:9502:9521  "asset == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _106)
                                                            }
                                                            /// @src 62:9470:9547  "subscriptionId == bytes32(0) || asset == address(0) || merchant == address(0)"
                                                            let expr_73 := expr_72
                                                            if iszero(expr_72)
                                                            {
                                                                expr_73 := /** @src 62:9525:9547  "merchant == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _107)
                                                            }
                                                            /// @src 62:9470:9564  "subscriptionId == bytes32(0) || asset == address(0) || merchant == address(0) || interval == 0"
                                                            let expr_74 := expr_73
                                                            if iszero(expr_73)
                                                            {
                                                                expr_74 := /** @src 62:9551:9564  "interval == 0" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:9551:9564  "interval == 0" */ expr_component_120, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff))
                                                            }
                                                            /// @src 62:9470:9599  "subscriptionId == bytes32(0) || asset == address(0) || merchant == address(0) || interval == 0..."
                                                            let expr_75 := expr_74
                                                            if iszero(expr_74)
                                                            {
                                                                expr_75 := /** @src 62:9588:9599  "end < start" */ lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:9588:9599  "end < start" */ expr_component_122, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff), and(/** @src 62:9588:9599  "end < start" */ expr_component_121, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff))
                                                            }
                                                            /// @src 62:9470:9619  "subscriptionId == bytes32(0) || asset == address(0) || merchant == address(0) || interval == 0..."
                                                            let expr_76 := expr_75
                                                            if iszero(expr_75)
                                                            {
                                                                expr_76 := /** @src 62:9603:9619  "maxPayments == 0" */ iszero(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ and(/** @src 62:9603:9619  "maxPayments == 0" */ expr_component_123, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ 0xffffffff))
                                                            }
                                                            /// @src 62:9470:9670  "subscriptionId == bytes32(0) || asset == address(0) || merchant == address(0) || interval == 0..."
                                                            let expr_77 := expr_76
                                                            if iszero(expr_76)
                                                            {
                                                                expr_77 := /** @src 62:9623:9670  "!_hasAsset(policy, asset, maximum, merchant, 0)" */ iszero(/** @src 62:9624:9670  "_hasAsset(policy, asset, maximum, merchant, 0)" */ fun_hasAsset_31712(_92, _106, expr_component_119, _107))
                                                            }
                                                            /// @src 62:9449:9707  "if (..."
                                                            if expr_77
                                                            {
                                                                /// @src 62:9692:9707  "InvalidPolicy()"
                                                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                                /// @src 62:9692:9707  "InvalidPolicy()"
                                                                revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                            }
                                                        }
                                                    }
                                                    default /// @src 62:8441:10732  "if (policy.module == IntentTypesV2.PolicyModule.Payroll) {..."
                                                    {
                                                        /// @src 62:8644:8661  "policy.moduleData"
                                                        let expr_offset_127, expr_length_75 := access_calldata_tail_bytes_calldata(_92, _95)
                                                        /// @src 62:8633:8725  "abi.decode(policy.moduleData, (address, address, uint256, bytes32, uint256, uint48, uint48))"
                                                        let expr_component_124, expr_component_125, expr_component_126, expr_component_127, expr_component_128, expr_component_129, expr_component_130 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_uint256t_uint48t_uint48(expr_offset_127, add(expr_offset_127, expr_length_75))
                                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                        let _108 := and(/** @src 62:8512:8725  "(address asset, address employee, uint256 maximum, bytes32 paymentId,, uint48 earliest, uint48 latest) =..." */ expr_component_124, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                        let _109 := and(/** @src 62:8512:8725  "(address asset, address employee, uint256 maximum, bytes32 paymentId,, uint48 earliest, uint48 latest) =..." */ expr_component_125, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                        /// @src 62:8760:8805  "asset == address(0) || employee == address(0)"
                                                        let expr_78 := /** @src 62:8760:8779  "asset == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _108)
                                                        /// @src 62:8760:8805  "asset == address(0) || employee == address(0)"
                                                        if iszero(expr_78)
                                                        {
                                                            expr_78 := /** @src 62:8783:8805  "employee == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _109)
                                                        }
                                                        /// @src 62:8760:8832  "asset == address(0) || employee == address(0) || paymentId == bytes32(0)"
                                                        let expr_79 := expr_78
                                                        if iszero(expr_78)
                                                        {
                                                            expr_79 := /** @src 62:8809:8832  "paymentId == bytes32(0)" */ iszero(expr_component_127)
                                                        }
                                                        /// @src 62:8760:8853  "asset == address(0) || employee == address(0) || paymentId == bytes32(0) || latest < earliest"
                                                        let expr_80 := expr_79
                                                        if iszero(expr_79)
                                                        {
                                                            expr_80 := /** @src 62:8836:8853  "latest < earliest" */ lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:8836:8853  "latest < earliest" */ expr_component_130, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff), and(/** @src 62:8836:8853  "latest < earliest" */ expr_component_129, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff))
                                                        }
                                                        /// @src 62:8760:8924  "asset == address(0) || employee == address(0) || paymentId == bytes32(0) || latest < earliest..."
                                                        let expr_81 := expr_80
                                                        if iszero(expr_80)
                                                        {
                                                            expr_81 := /** @src 62:8877:8924  "!_hasAsset(policy, asset, maximum, employee, 0)" */ iszero(/** @src 62:8878:8924  "_hasAsset(policy, asset, maximum, employee, 0)" */ fun_hasAsset_31712(_92, _108, expr_component_126, _109))
                                                        }
                                                        /// @src 62:8739:8961  "if (..."
                                                        if expr_81
                                                        {
                                                            /// @src 62:8946:8961  "InvalidPolicy()"
                                                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                            /// @src 62:8946:8961  "InvalidPolicy()"
                                                            revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                        }
                                                    }
                                                }
                                                default /// @src 62:7589:10732  "if (policy.module == IntentTypesV2.PolicyModule.TreasuryPayment) {..."
                                                {
                                                    /// @src 62:7941:7958  "policy.moduleData"
                                                    let expr_offset_128, expr_length_76 := access_calldata_tail_bytes_calldata(_92, _95)
                                                    /// @src 62:7930:8023  "abi.decode(policy.moduleData, (address, address, uint256, bytes32, bytes32, uint48, uint256))"
                                                    let expr_component_131, expr_component_132, expr_component_133, expr_component_134, expr_component_135, expr_component_136, expr_component_137 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_bytes32t_uint48t_uint256(expr_offset_128, add(expr_offset_128, expr_length_76))
                                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                    let _110 := and(/** @src 62:7668:8023  "(..." */ expr_component_131, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                    let _111 := and(/** @src 62:7668:8023  "(..." */ expr_component_132, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                    /// @src 62:8058:8104  "asset == address(0) || recipient == address(0)"
                                                    let expr_82 := /** @src 62:8058:8077  "asset == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _110)
                                                    /// @src 62:8058:8104  "asset == address(0) || recipient == address(0)"
                                                    if iszero(expr_82)
                                                    {
                                                        expr_82 := /** @src 62:8081:8104  "recipient == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _111)
                                                    }
                                                    /// @src 62:8058:8135  "asset == address(0) || recipient == address(0) || referenceHash == bytes32(0)"
                                                    let expr_83 := expr_82
                                                    if iszero(expr_82)
                                                    {
                                                        expr_83 := /** @src 62:8108:8135  "referenceHash == bytes32(0)" */ iszero(expr_component_134)
                                                    }
                                                    /// @src 62:8058:8207  "asset == address(0) || recipient == address(0) || referenceHash == bytes32(0)..."
                                                    let expr_84 := expr_83
                                                    if iszero(expr_83)
                                                    {
                                                        expr_84 := /** @src 62:8159:8207  "!_hasAsset(policy, asset, maximum, recipient, 0)" */ iszero(/** @src 62:8160:8207  "_hasAsset(policy, asset, maximum, recipient, 0)" */ fun_hasAsset_31712(_92, _110, expr_component_133, _111))
                                                    }
                                                    /// @src 62:8058:8297  "asset == address(0) || recipient == address(0) || referenceHash == bytes32(0)..."
                                                    let expr_85 := expr_84
                                                    if iszero(expr_84)
                                                    {
                                                        /// @src 62:8232:8296  "epochLength == 0 && (budgetId != bytes32(0) || epochBudget != 0)"
                                                        let expr_86 := /** @src 62:8232:8248  "epochLength == 0" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:8232:8248  "epochLength == 0" */ expr_component_136, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff))
                                                        /// @src 62:8232:8296  "epochLength == 0 && (budgetId != bytes32(0) || epochBudget != 0)"
                                                        if expr_86
                                                        {
                                                            /// @src 62:8253:8275  "budgetId != bytes32(0)"
                                                            let _112 := iszero(expr_component_135)
                                                            /// @src 62:8253:8295  "budgetId != bytes32(0) || epochBudget != 0"
                                                            let expr_87 := /** @src 62:8253:8275  "budgetId != bytes32(0)" */ iszero(_112)
                                                            /// @src 62:8253:8295  "budgetId != bytes32(0) || epochBudget != 0"
                                                            if _112
                                                            {
                                                                expr_87 := /** @src 62:8279:8295  "epochBudget != 0" */ iszero(iszero(expr_component_137))
                                                            }
                                                            /// @src 62:8232:8296  "epochLength == 0 && (budgetId != bytes32(0) || epochBudget != 0)"
                                                            expr_86 := expr_87
                                                        }
                                                        /// @src 62:8058:8297  "asset == address(0) || recipient == address(0) || referenceHash == bytes32(0)..."
                                                        expr_85 := expr_86
                                                    }
                                                    /// @src 62:8058:8387  "asset == address(0) || recipient == address(0) || referenceHash == bytes32(0)..."
                                                    let expr_88 := expr_85
                                                    if iszero(expr_85)
                                                    {
                                                        /// @src 62:8322:8386  "epochLength != 0 && (budgetId == bytes32(0) || epochBudget == 0)"
                                                        let expr_89 := /** @src 62:8322:8338  "epochLength != 0" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:8322:8338  "epochLength != 0" */ expr_component_136, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xffffffffffff)))
                                                        /// @src 62:8322:8386  "epochLength != 0 && (budgetId == bytes32(0) || epochBudget == 0)"
                                                        if expr_89
                                                        {
                                                            /// @src 62:8343:8385  "budgetId == bytes32(0) || epochBudget == 0"
                                                            let expr_90 := /** @src 62:8343:8365  "budgetId == bytes32(0)" */ iszero(expr_component_135)
                                                            /// @src 62:8343:8385  "budgetId == bytes32(0) || epochBudget == 0"
                                                            if iszero(expr_90)
                                                            {
                                                                expr_90 := /** @src 62:8369:8385  "epochBudget == 0" */ iszero(expr_component_137)
                                                            }
                                                            /// @src 62:8322:8386  "epochLength != 0 && (budgetId == bytes32(0) || epochBudget == 0)"
                                                            expr_89 := expr_90
                                                        }
                                                        /// @src 62:8058:8387  "asset == address(0) || recipient == address(0) || referenceHash == bytes32(0)..."
                                                        expr_88 := expr_89
                                                    }
                                                    /// @src 62:8037:8424  "if (..."
                                                    if expr_88
                                                    {
                                                        /// @src 62:8409:8424  "InvalidPolicy()"
                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                        /// @src 62:8409:8424  "InvalidPolicy()"
                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                    }
                                                }
                                            }
                                            default /// @src 62:6817:10732  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..."
                                            {
                                                /// @src 62:6986:7003  "policy.moduleData"
                                                let expr_offset_129, expr_length_77 := access_calldata_tail_bytes_calldata(_92, _95)
                                                /// @src 62:6975:7051  "abi.decode(policy.moduleData, (address, address, bytes32, uint256, uint256))"
                                                let expr_component_138, expr_component_139, expr_component_140, expr_component_141, expr_component_142 := abi_decode_address_payablet_address_payablet_bytes32t_uint256t_uint256(expr_offset_129, add(expr_offset_129, expr_length_77))
                                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                                let _113 := and(/** @src 62:6895:7051  "(address asset, address oracle, bytes32 approvedVaultsHash,,) =..." */ expr_component_138, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                                /// @src 62:7091:7118  "_yieldVaults(policy, asset)"
                                                let expr_mpos_30 := fun_yieldVaults(_92, _113)
                                                /// @src 62:7153:7196  "asset == address(0) || oracle == address(0)"
                                                let expr_91 := /** @src 62:7153:7172  "asset == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _113)
                                                /// @src 62:7153:7196  "asset == address(0) || oracle == address(0)"
                                                if iszero(expr_91)
                                                {
                                                    expr_91 := /** @src 62:7176:7196  "oracle == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:6895:7051  "(address asset, address oracle, bytes32 approvedVaultsHash,,) =..." */ expr_component_139, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                }
                                                /// @src 62:7153:7225  "asset == address(0) || oracle == address(0) || !_hasToken(policy, asset)"
                                                let expr_92 := expr_91
                                                if iszero(expr_91)
                                                {
                                                    expr_92 := /** @src 62:7200:7225  "!_hasToken(policy, asset)" */ iszero(/** @src 62:7201:7225  "_hasToken(policy, asset)" */ fun_hasToken(_92, _113))
                                                }
                                                /// @src 62:7153:7246  "asset == address(0) || oracle == address(0) || !_hasToken(policy, asset) || vaults.length < 2"
                                                let expr_93 := expr_92
                                                if iszero(expr_92)
                                                {
                                                    expr_93 := /** @src 62:7229:7246  "vaults.length < 2" */ lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:7229:7242  "vaults.length" */ expr_mpos_30), /** @src 62:5028:5063  "IntentTypesV2.PolicyModule.Approval" */ 2)
                                                }
                                                /// @src 62:7153:7291  "asset == address(0) || oracle == address(0) || !_hasToken(policy, asset) || vaults.length < 2..."
                                                let expr_94 := expr_93
                                                if iszero(expr_93)
                                                {
                                                    expr_94 := /** @src 62:7270:7291  "_hasDuplicate(vaults)" */ fun_hasDuplicate(expr_mpos_30)
                                                }
                                                /// @src 62:7153:7361  "asset == address(0) || oracle == address(0) || !_hasToken(policy, asset) || vaults.length < 2..."
                                                let expr_95 := expr_94
                                                if iszero(expr_94)
                                                {
                                                    /// @src 62:7316:7329  "vaults.length"
                                                    let expr_96 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:7316:7329  "vaults.length" */ expr_mpos_30)
                                                    /// @src 62:7305:7338  "abi.encode(vaults.length, vaults)"
                                                    let expr_mpos_31 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                                                    /// @src 62:7305:7338  "abi.encode(vaults.length, vaults)"
                                                    let _114 := add(expr_mpos_31, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                    let tail := add(/** @src 62:7305:7338  "abi.encode(vaults.length, vaults)" */ expr_mpos_31, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ 96)
                                                    mstore(_114, expr_96)
                                                    mstore(add(/** @src 62:7305:7338  "abi.encode(vaults.length, vaults)" */ expr_mpos_31, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), 64)
                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                    let pos := tail
                                                    let length := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_mpos_30)
                                                    mstore(tail, length)
                                                    pos := add(/** @src 62:7305:7338  "abi.encode(vaults.length, vaults)" */ expr_mpos_31, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ 128)
                                                    let srcPtr := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_mpos_30, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                    let i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                    for { }
                                                    lt(i, length)
                                                    {
                                                        i := add(i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                                                    }
                                                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                    {
                                                        mstore(pos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(srcPtr), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                        pos := add(pos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                                                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                                                        srcPtr := add(srcPtr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                                                    }
                                                    /// @src 62:7305:7338  "abi.encode(vaults.length, vaults)"
                                                    let _115 := sub(pos, expr_mpos_31)
                                                    mstore(expr_mpos_31, add(_115, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                                                    /// @src 62:7305:7338  "abi.encode(vaults.length, vaults)"
                                                    finalize_allocation(expr_mpos_31, _115)
                                                    /// @src 62:7153:7361  "asset == address(0) || oracle == address(0) || !_hasToken(policy, asset) || vaults.length < 2..."
                                                    expr_95 := /** @src 62:7295:7361  "keccak256(abi.encode(vaults.length, vaults)) != approvedVaultsHash" */ iszero(eq(/** @src 62:7295:7339  "keccak256(abi.encode(vaults.length, vaults))" */ keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _114, mload(/** @src 62:7295:7339  "keccak256(abi.encode(vaults.length, vaults))" */ expr_mpos_31)), /** @src 62:7295:7361  "keccak256(abi.encode(vaults.length, vaults)) != approvedVaultsHash" */ expr_component_140))
                                                }
                                                /// @src 62:7132:7398  "if (..."
                                                if expr_95
                                                {
                                                    /// @src 62:7383:7398  "InvalidPolicy()"
                                                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                    /// @src 62:7383:7398  "InvalidPolicy()"
                                                    revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                }
                                                /// @src 62:7417:7426  "uint256 i"
                                                let var_i_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                /// @src 62:7417:7426  "uint256 i"
                                                var_i_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                                /// @src 62:7412:7573  "for (uint256 i; i < vaults.length; ++i) {..."
                                                for { }
                                                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                                                /// @src 62:7417:7426  "uint256 i"
                                                {
                                                    /// @src 62:7447:7450  "++i"
                                                    var_i_6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:7447:7450  "++i" */ var_i_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                                                }
                                                /// @src 62:7447:7450  "++i"
                                                {
                                                    /// @src 62:7428:7445  "i < vaults.length"
                                                    if iszero(lt(var_i_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:7432:7445  "vaults.length" */ expr_mpos_30)))
                                                    /// @src 62:7428:7445  "i < vaults.length"
                                                    { break }
                                                    /// @src 62:7470:7558  "if (!_hasAsset(policy, vaults[i], type(uint256).max, account, 0)) revert InvalidPolicy()"
                                                    if /** @src 62:7474:7534  "!_hasAsset(policy, vaults[i], type(uint256).max, account, 0)" */ iszero(/** @src 62:7475:7534  "_hasAsset(policy, vaults[i], type(uint256).max, account, 0)" */ fun_hasAsset(_92, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(/** @src 62:7493:7502  "vaults[i]" */ memory_array_index_access_address_dyn(expr_mpos_30, var_i_6)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:7475:7534  "_hasAsset(policy, vaults[i], type(uint256).max, account, 0)" */ value1))
                                                    /// @src 62:7470:7558  "if (!_hasAsset(policy, vaults[i], type(uint256).max, account, 0)) revert InvalidPolicy()"
                                                    {
                                                        /// @src 62:7543:7558  "InvalidPolicy()"
                                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                        /// @src 62:7543:7558  "InvalidPolicy()"
                                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                                    }
                                                }
                                            }
                                        }
                                        default /// @src 62:6235:10732  "if (policy.module == IntentTypesV2.PolicyModule.DeFiWithdrawal) {..."
                                        {
                                            /// @src 62:6430:6447  "policy.moduleData"
                                            let expr_offset_130, expr_length_78 := access_calldata_tail_bytes_calldata(_92, _95)
                                            /// @src 62:6419:6495  "abi.decode(policy.moduleData, (address, address, address, uint256, uint256))"
                                            let expr_component_143, expr_component_144, expr_component_145, expr_component_146, expr_component_147 := abi_decode_address_payablet_address_payablet_address_payablet_uint256t_uint256(expr_offset_130, add(expr_offset_130, expr_length_78))
                                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                            let _116 := and(/** @src 62:6313:6495  "(address vault, address asset, address recipient, uint256 maxShares, uint256 minAssets) =..." */ expr_component_143, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                            let _117 := and(/** @src 62:6313:6495  "(address vault, address asset, address recipient, uint256 maxShares, uint256 minAssets) =..." */ expr_component_144, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                            let _118 := and(/** @src 62:6313:6495  "(address vault, address asset, address recipient, uint256 maxShares, uint256 minAssets) =..." */ expr_component_145, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                            /// @src 62:6530:6572  "vault == address(0) || asset == address(0)"
                                            let expr_97 := /** @src 62:6530:6549  "vault == address(0)" */ iszero(_116)
                                            /// @src 62:6530:6572  "vault == address(0) || asset == address(0)"
                                            if iszero(expr_97)
                                            {
                                                expr_97 := /** @src 62:6553:6572  "asset == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _117)
                                            }
                                            /// @src 62:6530:6590  "vault == address(0) || asset == address(0) || vault == asset"
                                            let expr_98 := expr_97
                                            if iszero(expr_97)
                                            {
                                                expr_98 := /** @src 62:6576:6590  "vault == asset" */ eq(_116, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _117)
                                            }
                                            /// @src 62:6530:6617  "vault == address(0) || asset == address(0) || vault == asset || recipient == address(0)"
                                            let expr_99 := expr_98
                                            if iszero(expr_98)
                                            {
                                                expr_99 := /** @src 62:6594:6617  "recipient == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _118)
                                            }
                                            /// @src 62:6530:6689  "vault == address(0) || asset == address(0) || vault == asset || recipient == address(0)..."
                                            let expr_100 := expr_99
                                            if iszero(expr_99)
                                            {
                                                expr_100 := /** @src 62:6641:6689  "!_hasAsset(policy, vault, maxShares, account, 0)" */ iszero(/** @src 62:6642:6689  "_hasAsset(policy, vault, maxShares, account, 0)" */ fun_hasAsset_31712(_92, _116, expr_component_146, value1))
                                            }
                                            /// @src 62:6530:6763  "vault == address(0) || asset == address(0) || vault == asset || recipient == address(0)..."
                                            let expr_101 := expr_100
                                            if iszero(expr_100)
                                            {
                                                expr_101 := /** @src 62:6713:6763  "!_hasAsset(policy, asset, 0, recipient, minAssets)" */ iszero(/** @src 62:6714:6763  "_hasAsset(policy, asset, 0, recipient, minAssets)" */ fun_hasAsset_31718(_92, _117, _118, expr_component_147))
                                            }
                                            /// @src 62:6509:6800  "if (..."
                                            if expr_101
                                            {
                                                /// @src 62:6785:6800  "InvalidPolicy()"
                                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                                /// @src 62:6785:6800  "InvalidPolicy()"
                                                revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                            }
                                        }
                                    }
                                    default /// @src 62:5451:10732  "if (policy.module == IntentTypesV2.PolicyModule.DeFiDeposit) {..."
                                    {
                                        /// @src 62:5761:5778  "policy.moduleData"
                                        let expr_offset_131, expr_length_79 := access_calldata_tail_bytes_calldata(_92, _95)
                                        /// @src 62:5750:5835  "abi.decode(policy.moduleData, (address, address, address, uint256, uint256, uint256))"
                                        let expr_component_148, expr_component_149, expr_component_150, expr_component_151, expr_component_152, expr_component_153 := abi_decode_address_payablet_address_payablet_address_payablet_uint256t_uint256t_uint256(expr_offset_131, add(expr_offset_131, expr_length_79))
                                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                        let _119 := and(/** @src 62:5526:5835  "(..." */ expr_component_148, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                        let _120 := and(/** @src 62:5526:5835  "(..." */ expr_component_149, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                        let _121 := and(/** @src 62:5526:5835  "(..." */ expr_component_150, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                        /// @src 62:5870:5912  "vault == address(0) || asset == address(0)"
                                        let expr_102 := /** @src 62:5870:5889  "vault == address(0)" */ iszero(_119)
                                        /// @src 62:5870:5912  "vault == address(0) || asset == address(0)"
                                        if iszero(expr_102)
                                        {
                                            expr_102 := /** @src 62:5893:5912  "asset == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _120)
                                        }
                                        /// @src 62:5870:5930  "vault == address(0) || asset == address(0) || vault == asset"
                                        let expr_103 := expr_102
                                        if iszero(expr_102)
                                        {
                                            expr_103 := /** @src 62:5916:5930  "vault == asset" */ eq(_119, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _120)
                                        }
                                        /// @src 62:5870:5959  "vault == address(0) || asset == address(0) || vault == asset || beneficiary == address(0)"
                                        let expr_104 := expr_103
                                        if iszero(expr_103)
                                        {
                                            expr_104 := /** @src 62:5934:5959  "beneficiary == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _121)
                                        }
                                        /// @src 62:5870:6031  "vault == address(0) || asset == address(0) || vault == asset || beneficiary == address(0)..."
                                        let expr_105 := expr_104
                                        if iszero(expr_104)
                                        {
                                            expr_105 := /** @src 62:5983:6031  "!_hasAsset(policy, asset, maxAssets, account, 0)" */ iszero(/** @src 62:5984:6031  "_hasAsset(policy, asset, maxAssets, account, 0)" */ fun_hasAsset_31712(_92, _120, expr_component_151, value1))
                                        }
                                        /// @src 62:5870:6107  "vault == address(0) || asset == address(0) || vault == asset || beneficiary == address(0)..."
                                        let expr_106 := expr_105
                                        if iszero(expr_105)
                                        {
                                            expr_106 := /** @src 62:6055:6107  "!_hasAsset(policy, vault, 0, beneficiary, minShares)" */ iszero(/** @src 62:6056:6107  "_hasAsset(policy, vault, 0, beneficiary, minShares)" */ fun_hasAsset_31718(_92, _119, _121, expr_component_152))
                                        }
                                        /// @src 62:5870:6181  "vault == address(0) || asset == address(0) || vault == asset || beneficiary == address(0)..."
                                        let expr_107 := expr_106
                                        if iszero(expr_106)
                                        {
                                            expr_107 := /** @src 62:6131:6181  "!_hasAllowance(policy, asset, vault, allowanceCap)" */ iszero(/** @src 62:6132:6181  "_hasAllowance(policy, asset, vault, allowanceCap)" */ fun_hasAllowance(_92, _120, _119, expr_component_153))
                                        }
                                        /// @src 62:5849:6218  "if (..."
                                        if expr_107
                                        {
                                            /// @src 62:6203:6218  "InvalidPolicy()"
                                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                            /// @src 62:6203:6218  "InvalidPolicy()"
                                            revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                        }
                                    }
                                }
                                default /// @src 62:5007:10732  "if (policy.module == IntentTypesV2.PolicyModule.Approval) {..."
                                {
                                    /// @src 62:5176:5193  "policy.moduleData"
                                    let expr_offset_132, expr_length_80 := access_calldata_tail_bytes_calldata(_92, _95)
                                    /// @src 62:5165:5229  "abi.decode(policy.moduleData, (address, address, uint256, bool))"
                                    let expr_component_154, expr_component_155, expr_component_156, expr_component_157 := abi_decode_address_payablet_address_payablet_uint256t_bool(expr_offset_132, add(expr_offset_132, expr_length_80))
                                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                    let _122 := and(/** @src 62:5079:5229  "(address token, address spender, uint256 maximum, bool requireZero) =..." */ expr_component_154, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                    let _123 := and(/** @src 62:5079:5229  "(address token, address spender, uint256 maximum, bool requireZero) =..." */ expr_component_155, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                    /// @src 62:5264:5308  "token == address(0) || spender == address(0)"
                                    let expr_108 := /** @src 62:5264:5283  "token == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _122)
                                    /// @src 62:5264:5308  "token == address(0) || spender == address(0)"
                                    if iszero(expr_108)
                                    {
                                        expr_108 := /** @src 62:5287:5308  "spender == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _123)
                                    }
                                    /// @src 62:5264:5397  "token == address(0) || spender == address(0)..."
                                    let expr_109 := expr_108
                                    if iszero(expr_108)
                                    {
                                        /// @src 62:5371:5396  "requireZero ? 0 : maximum"
                                        let expr_110 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                        /// @src 62:5371:5396  "requireZero ? 0 : maximum"
                                        switch expr_component_157
                                        case 0 {
                                            expr_110 := expr_component_156
                                        }
                                        default {
                                            expr_110 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                                        }
                                        /// @src 62:5264:5397  "token == address(0) || spender == address(0)..."
                                        expr_109 := /** @src 62:5332:5397  "!_hasAllowance(policy, token, spender, requireZero ? 0 : maximum)" */ iszero(/** @src 62:5333:5397  "_hasAllowance(policy, token, spender, requireZero ? 0 : maximum)" */ fun_hasAllowance(_92, _122, _123, expr_110))
                                    }
                                    /// @src 62:5243:5434  "if (..."
                                    if expr_109
                                    {
                                        /// @src 62:5419:5434  "InvalidPolicy()"
                                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                        /// @src 62:5419:5434  "InvalidPolicy()"
                                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                    }
                                }
                            }
                            default /// @src 62:4507:10732  "if (policy.module == IntentTypesV2.PolicyModule.Swap) {..."
                            {
                                /// @src 62:4671:4688  "policy.moduleData"
                                let expr_offset_133, expr_length_81 := access_calldata_tail_bytes_calldata(_92, _95)
                                /// @src 62:4660:4727  "abi.decode(policy.moduleData, (address, address, address, address))"
                                let expr_component_158, expr_component_159, expr_component_160, expr_component_161 := abi_decode_address_payablet_address_payablet_address_payablet_address_payable(expr_offset_133, add(expr_offset_133, expr_length_81))
                                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                                let _124 := and(/** @src 62:4575:4727  "(address router, address input, address output, address recipient) =..." */ expr_component_159, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                let _125 := and(/** @src 62:4575:4727  "(address router, address input, address output, address recipient) =..." */ expr_component_160, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                let _126 := and(/** @src 62:4575:4727  "(address router, address input, address output, address recipient) =..." */ expr_component_161, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                                /// @src 62:4762:4805  "router == address(0) || input == address(0)"
                                let expr_111 := /** @src 62:4762:4782  "router == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:4575:4727  "(address router, address input, address output, address recipient) =..." */ expr_component_158, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                                /// @src 62:4762:4805  "router == address(0) || input == address(0)"
                                if iszero(expr_111)
                                {
                                    expr_111 := /** @src 62:4786:4805  "input == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _124)
                                }
                                /// @src 62:4762:4829  "router == address(0) || input == address(0) || output == address(0)"
                                let expr_112 := expr_111
                                if iszero(expr_111)
                                {
                                    expr_112 := /** @src 62:4809:4829  "output == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _125)
                                }
                                /// @src 62:4762:4848  "router == address(0) || input == address(0) || output == address(0) || input == output"
                                let expr_113 := expr_112
                                if iszero(expr_112)
                                {
                                    expr_113 := /** @src 62:4833:4848  "input == output" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _124, _125)
                                }
                                /// @src 62:4762:4895  "router == address(0) || input == address(0) || output == address(0) || input == output..."
                                let expr_114 := expr_113
                                if iszero(expr_113)
                                {
                                    expr_114 := /** @src 62:4872:4895  "recipient == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _126)
                                }
                                /// @src 62:4762:4953  "router == address(0) || input == address(0) || output == address(0) || input == output..."
                                let expr_115 := expr_114
                                if iszero(expr_114)
                                {
                                    expr_115 := /** @src 62:4899:4953  "!_hasSwapShapeAssets(policy, input, output, recipient)" */ iszero(/** @src 62:4900:4953  "_hasSwapShapeAssets(policy, input, output, recipient)" */ fun_hasSwapShapeAssets(_92, _124, _125, _126))
                                }
                                /// @src 62:4741:4990  "if (..."
                                if expr_115
                                {
                                    /// @src 62:4975:4990  "InvalidPolicy()"
                                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                    /// @src 62:4975:4990  "InvalidPolicy()"
                                    revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                }
                            }
                        }
                        default /// @src 62:3723:10732  "if (policy.module == IntentTypesV2.PolicyModule.Transfer) {..."
                        {
                            /// @src 62:3930:3947  "policy.moduleData"
                            let expr_offset_134, expr_length_82 := access_calldata_tail_bytes_calldata(_92, _95)
                            /// @src 62:3919:4000  "abi.decode(policy.moduleData, (address, address, uint256, bool, address, bytes4))"
                            let expr_component_162, expr_component_163, expr_component_164, expr_component_165, expr_component_166, expr_component_167 := abi_decode_address_payablet_address_payablet_uint256t_boolt_address_payablet_bytes4(expr_offset_134, add(expr_offset_134, expr_length_82))
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            let _127 := and(/** @src 62:3795:4000  "(address token, address recipient, uint256 maximum, bool nativeTransfer, address target, bytes4 selector) =..." */ expr_component_162, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                            let _128 := and(/** @src 62:3795:4000  "(address token, address recipient, uint256 maximum, bool nativeTransfer, address target, bytes4 selector) =..." */ expr_component_163, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                            let _129 := and(/** @src 62:3795:4000  "(address token, address recipient, uint256 maximum, bool nativeTransfer, address target, bytes4 selector) =..." */ expr_component_166, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                            /// @src 62:4018:4065  "recipient == address(0) || target == address(0)"
                            let expr_116 := /** @src 62:4018:4041  "recipient == address(0)" */ iszero(_128)
                            /// @src 62:4018:4065  "recipient == address(0) || target == address(0)"
                            if iszero(expr_116)
                            {
                                expr_116 := /** @src 62:4045:4065  "target == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _129)
                            }
                            /// @src 62:4014:4089  "if (recipient == address(0) || target == address(0)) revert InvalidPolicy()"
                            if expr_116
                            {
                                /// @src 62:4074:4089  "InvalidPolicy()"
                                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                /// @src 62:4074:4089  "InvalidPolicy()"
                                revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                            }
                            /// @src 62:4103:4491  "if (nativeTransfer) {..."
                            switch expr_component_165
                            case 0 {
                                /// @src 62:4278:4316  "token == address(0) || target != token"
                                let expr_117 := /** @src 62:4278:4297  "token == address(0)" */ iszero(_127)
                                /// @src 62:4278:4316  "token == address(0) || target != token"
                                if iszero(expr_117)
                                {
                                    expr_117 := /** @src 62:4301:4316  "target != token" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _129, /** @src 62:4301:4316  "target != token" */ _127))
                                }
                                /// @src 62:4278:4349  "token == address(0) || target != token || selector != TRANSFER_SELECTOR"
                                let expr_118 := expr_117
                                if iszero(expr_117)
                                {
                                    expr_118 := /** @src 62:4320:4349  "selector != TRANSFER_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:4320:4349  "selector != TRANSFER_SELECTOR" */ expr_component_167, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:709:733  "IERC20.transfer.selector" */ shl(224, 0xa9059cbb)))
                                }
                                /// @src 62:4278:4421  "token == address(0) || target != token || selector != TRANSFER_SELECTOR..."
                                let expr_119 := expr_118
                                if iszero(expr_118)
                                {
                                    expr_119 := /** @src 62:4373:4421  "!_hasAsset(policy, token, maximum, recipient, 0)" */ iszero(/** @src 62:4374:4421  "_hasAsset(policy, token, maximum, recipient, 0)" */ fun_hasAsset_31712(_92, _127, expr_component_164, _128))
                                }
                                /// @src 62:4257:4491  "if (..."
                                if expr_119
                                {
                                    /// @src 62:4461:4476  "InvalidPolicy()"
                                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                    /// @src 62:4461:4476  "InvalidPolicy()"
                                    revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                }
                            }
                            default /// @src 62:4103:4491  "if (nativeTransfer) {..."
                            {
                                /// @src 62:4145:4164  "token != address(0)"
                                let _130 := iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _127)
                                /// @src 62:4145:4187  "token != address(0) || target != recipient"
                                let expr_120 := /** @src 62:4145:4164  "token != address(0)" */ iszero(_130)
                                /// @src 62:4145:4187  "token != address(0) || target != recipient"
                                if _130
                                {
                                    expr_120 := /** @src 62:4168:4187  "target != recipient" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _129, /** @src 62:4168:4187  "target != recipient" */ _128))
                                }
                                /// @src 62:4145:4212  "token != address(0) || target != recipient || selector != bytes4(0)"
                                let expr_121 := expr_120
                                if iszero(expr_120)
                                {
                                    expr_121 := /** @src 62:4191:4212  "selector != bytes4(0)" */ iszero(iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:4191:4212  "selector != bytes4(0)" */ expr_component_167, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff))))
                                }
                                /// @src 62:4141:4236  "if (token != address(0) || target != recipient || selector != bytes4(0)) revert InvalidPolicy()"
                                if expr_121
                                {
                                    /// @src 62:4221:4236  "InvalidPolicy()"
                                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:3164:3179  "InvalidPolicy()" */ shl(224, 0xd06b96b1))
                                    /// @src 62:4221:4236  "InvalidPolicy()"
                                    revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, 4)
                                }
                            }
                        }
                        return(0, 0)
                    }
                    case 0xe7e01956 {
                        if callvalue() { revert(0, 0) }
                        if slt(add(calldatasize(), not(3)), 96) { revert(0, 0) }
                        let offset_2 := calldataload(4)
                        if gt(offset_2, 0xffffffffffffffff) { revert(0, 0) }
                        if slt(add(sub(calldatasize(), offset_2), not(3)), 192) { revert(0, 0) }
                        let value1_1 := abi_decode_address()
                        fun_validateOutcome(add(4, offset_2), value1_1, calldataload(68))
                        return(0, 0)
                    }
                }
                revert(0, 0)
            }
            function abi_decode_address() -> value
            {
                value := calldataload(36)
                if iszero(eq(value, and(value, sub(shl(160, 1), 1)))) { revert(0, 0) }
            }
            function access_calldata_tail_bytes_calldata(base_ref, ptr_to_tail) -> addr, length
            {
                let rel_offset_of_tail := calldataload(ptr_to_tail)
                if iszero(slt(rel_offset_of_tail, add(sub(calldatasize(), base_ref), not(30)))) { revert(0, 0) }
                let addr_1 := add(base_ref, rel_offset_of_tail)
                length := calldataload(addr_1)
                if gt(length, 0xffffffffffffffff) { revert(0, 0) }
                addr := add(addr_1, 0x20)
                if sgt(addr, sub(calldatasize(), length)) { revert(0, 0) }
            }
            function abi_decode_address_payable(offset) -> value
            {
                value := calldataload(offset)
                if iszero(eq(value, and(value, sub(shl(160, 1), 1)))) { revert(0, 0) }
            }
            function abi_decode_address_payablet_address_payablet_address_payablet_address_payable(headStart, dataEnd) -> value0, value1, value2, value3
            {
                if slt(sub(dataEnd, headStart), 128) { revert(0, 0) }
                value0 := abi_decode_address_payable(headStart)
                value1 := abi_decode_address_payable(add(headStart, 32))
                value2 := abi_decode_address_payable(add(headStart, 64))
                value3 := abi_decode_address_payable(add(headStart, 96))
            }
            function calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(base_ref, length) -> addr
            {
                if iszero(length)
                {
                    mstore(0, shl(224, 0x4e487b71))
                    mstore(4, 0x32)
                    revert(0, 0x24)
                }
                let rel_offset_of_tail := calldataload(base_ref)
                if iszero(slt(rel_offset_of_tail, add(sub(calldatasize(), base_ref), not(126)))) { revert(0, 0) }
                addr := add(base_ref, rel_offset_of_tail)
            }
            function calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata(base_ref, length, index) -> addr
            {
                if iszero(lt(index, length))
                {
                    mstore(0, shl(224, 0x4e487b71))
                    mstore(4, 0x32)
                    revert(0, 0x24)
                }
                let rel_offset_of_tail := calldataload(add(base_ref, shl(5, index)))
                if iszero(slt(rel_offset_of_tail, add(sub(calldatasize(), base_ref), not(126))))
                {
                    revert(/** @src -1:-1:-1 */ 0, 0)
                }
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                addr := add(base_ref, rel_offset_of_tail)
            }
            function read_from_calldatat_address(ptr) -> returnValue
            {
                let value := calldataload(ptr)
                if iszero(eq(value, and(value, sub(shl(160, 1), 1)))) { revert(0, 0) }
                returnValue := value
            }
            function finalize_allocation(memPtr, size)
            {
                let newFreePtr := add(memPtr, and(add(size, 31), /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                if or(gt(newFreePtr, 0xffffffffffffffff), lt(newFreePtr, memPtr))
                {
                    mstore(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x4e487b71))
                    mstore(4, 0x41)
                    revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x24)
                }
                mstore(64, newFreePtr)
            }
            function abi_decode_available_length_bytes(src, length, end) -> array
            {
                if gt(length, 0xffffffffffffffff)
                {
                    mstore(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x4e487b71))
                    mstore(4, 0x41)
                    revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x24)
                }
                let memPtr := mload(64)
                finalize_allocation(memPtr, add(and(add(length, 31), /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20))
                array := memPtr
                mstore(memPtr, length)
                if gt(add(src, length), end)
                {
                    revert(/** @src -1:-1:-1 */ 0, 0)
                }
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                calldatacopy(add(memPtr, 0x20), src, length)
                mstore(add(add(memPtr, length), 0x20), /** @src -1:-1:-1 */ 0)
            }
            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
            function access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(base_ref, ptr_to_tail) -> addr, length
            {
                let rel_offset_of_tail := calldataload(ptr_to_tail)
                if iszero(slt(rel_offset_of_tail, add(sub(calldatasize(), base_ref), not(30)))) { revert(0, 0) }
                let addr_1 := add(base_ref, rel_offset_of_tail)
                length := calldataload(addr_1)
                if gt(length, 0xffffffffffffffff) { revert(0, 0) }
                addr := add(addr_1, 0x20)
                if sgt(addr, sub(calldatasize(), mul(length, 0xa0))) { revert(0, 0) }
            }
            function calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(base_ref, length, index) -> addr
            {
                if iszero(lt(index, length))
                {
                    mstore(0, shl(224, 0x4e487b71))
                    mstore(4, 0x32)
                    revert(0, 0x24)
                }
                addr := add(base_ref, mul(index, 160))
            }
            function access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(base_ref, ptr_to_tail) -> addr, length
            {
                let rel_offset_of_tail := calldataload(ptr_to_tail)
                if iszero(slt(rel_offset_of_tail, add(sub(calldatasize(), base_ref), not(30)))) { revert(0, 0) }
                let addr_1 := add(base_ref, rel_offset_of_tail)
                length := calldataload(addr_1)
                if gt(length, 0xffffffffffffffff) { revert(0, 0) }
                addr := add(addr_1, 0x20)
                if sgt(addr, sub(calldatasize(), mul(length, 0x60))) { revert(0, 0) }
            }
            function calldata_array_index_access_struct_AllowanceConstraint_calldata_dyn_calldata(base_ref, length, index) -> addr
            {
                if iszero(lt(index, length))
                {
                    mstore(0, shl(224, 0x4e487b71))
                    mstore(4, 0x32)
                    revert(0, 0x24)
                }
                addr := add(base_ref, mul(index, 96))
            }
            function abi_decode_bytes4(offset) -> value
            {
                value := calldataload(offset)
                if iszero(eq(value, and(value, shl(224, 0xffffffff)))) { revert(0, 0) }
            }
            function abi_decode_uint48(offset) -> value
            {
                value := calldataload(offset)
                if iszero(eq(value, and(value, 0xffffffffffff))) { revert(0, 0) }
            }
            function abi_decode_address_payablet_bytes4t_uint256t_uint256t_address_payablet_bytes32t_uint48(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5, value6
            {
                if slt(sub(dataEnd, headStart), 224) { revert(0, 0) }
                value0 := abi_decode_address_payable(headStart)
                value1 := abi_decode_bytes4(add(headStart, 32))
                value2 := calldataload(add(headStart, 64))
                value3 := calldataload(add(headStart, 96))
                value4 := abi_decode_address_payable(add(headStart, 128))
                value5 := calldataload(add(headStart, 160))
                value6 := abi_decode_uint48(add(headStart, 192))
            }
            /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
            function abi_decode_bytes32t_address_payablet_address_payablet_uint256t_uint48t_uint48t_uint48t_uint32(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5, value6, value7
            {
                if slt(sub(dataEnd, headStart), 256)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(headStart)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_uint48(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
                value5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_uint48(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 160))
                value6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_uint48(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 192))
                let value := calldataload(add(headStart, 224))
                if iszero(eq(value, and(value, 0xffffffff)))
                {
                    revert(/** @src -1:-1:-1 */ 0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value7 := value
            }
            function abi_decode_address_payablet_address_payablet_uint256t_bytes32t_uint256t_uint48t_uint48(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5, value6
            {
                if slt(sub(dataEnd, headStart), 224)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
                value5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_uint48(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 160))
                value6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_uint48(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 192))
            }
            function abi_decode_address_payablet_address_payablet_uint256t_bytes32t_bytes32t_uint48t_uint256(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5, value6
            {
                if slt(sub(dataEnd, headStart), 224)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
                value5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_uint48(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 160))
                value6 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 192))
            }
            function abi_decode_address_payablet_address_payablet_bytes32t_uint256t_uint256(headStart, dataEnd) -> value0, value1, value2, value3, value4
            {
                if slt(sub(dataEnd, headStart), 160)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
            }
            function memory_array_index_access_address_dyn(baseRef, index) -> addr
            {
                if iszero(lt(index, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ baseRef)))
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    mstore(0, shl(224, 0x4e487b71))
                    mstore(4, 0x32)
                    revert(0, 0x24)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                addr := add(add(baseRef, shl(5, index)), 32)
            }
            function abi_decode_address_payablet_address_payablet_address_payablet_uint256t_uint256(headStart, dataEnd) -> value0, value1, value2, value3, value4
            {
                if slt(sub(dataEnd, headStart), 160)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
            }
            function abi_decode_address_payablet_address_payablet_address_payablet_uint256t_uint256t_uint256(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5
            {
                if slt(sub(dataEnd, headStart), 192)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
                value5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 160))
            }
            function abi_decode_bool(offset) -> value
            {
                value := calldataload(offset)
                if iszero(eq(value, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ iszero(iszero(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value)))) { revert(0, 0) }
            }
            function abi_decode_address_payablet_address_payablet_uint256t_bool(headStart, dataEnd) -> value0, value1, value2, value3
            {
                if slt(sub(dataEnd, headStart), 128)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := abi_decode_bool(add(headStart, 96))
            }
            function abi_decode_address_payablet_address_payablet_uint256t_boolt_address_payablet_bytes4(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5
            {
                if slt(sub(dataEnd, headStart), 192)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 64))
                value3 := abi_decode_bool(add(headStart, 96))
                value4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 128))
                value5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_bytes4(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ add(headStart, 160))
            }
            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
            function abi_decode_address_payablet_address_payablet_uint256t_bytes32t_address_payablet_uint256t_address_payablet_uint256t_uint8t_address_payablet_uint256t_bool(headStart, dataEnd) -> value0, value1, value2, value3, value4, value5, value6, value7, value8, value9, value10, value11
            {
                if slt(sub(dataEnd, headStart), 384) { revert(0, 0) }
                value0 := abi_decode_address_payable(headStart)
                value1 := abi_decode_address_payable(add(headStart, 32))
                value2 := calldataload(add(headStart, 64))
                value3 := calldataload(add(headStart, 96))
                value4 := abi_decode_address_payable(add(headStart, 128))
                value5 := calldataload(add(headStart, 160))
                value6 := abi_decode_address_payable(add(headStart, 192))
                value7 := calldataload(add(headStart, 224))
                let value := calldataload(add(headStart, 256))
                if iszero(eq(value, and(value, 0xff)))
                {
                    revert(/** @src -1:-1:-1 */ 0, 0)
                }
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                value8 := value
                value9 := abi_decode_address_payable(add(headStart, 288))
                value10 := calldataload(add(headStart, 320))
                value11 := /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ abi_decode_bool(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(headStart, 352))
            }
            /// @ast-id 62522 @src 62:14803:16447  "function validateOutcome(IntentTypesV2.Policy calldata policy, address account, uint256 totalSpent) external view {..."
            function fun_validateOutcome(var_policy_offset, var_account, var_totalSpent)
            {
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                let value := calldataload(var_policy_offset)
                let _1 := iszero(lt(value, 12))
                if _1
                {
                    revert(/** @src -1:-1:-1 */ 0, 0)
                }
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src -1:-1:-1 */ 0
                /// @src 62:14927:15086  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..."
                if /** @src 62:14931:14989  "policy.module == IntentTypesV2.PolicyModule.YieldRebalance" */ eq(value, /** @src 62:14948:14989  "IntentTypesV2.PolicyModule.YieldRebalance" */ 6)
                /// @src 62:14927:15086  "if (policy.module == IntentTypesV2.PolicyModule.YieldRebalance) {..."
                {
                    /// @src 62:27122:27139  "policy.moduleData"
                    let expr_offset, expr_length := access_calldata_tail_bytes_calldata(var_policy_offset, add(var_policy_offset, 160))
                    /// @src 62:27111:27187  "abi.decode(policy.moduleData, (address, address, bytes32, uint256, uint256))"
                    let expr_component, expr_component_1, expr_component_2, expr_component_3, expr_component_4 := abi_decode_address_payablet_address_payablet_bytes32t_uint256t_uint256(expr_offset, add(expr_offset, expr_length))
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    let _2 := and(/** @src 62:27016:27187  "(address asset, address oracle,, uint256 maxMovement, uint256 minPortfolioValue) =..." */ expr_component, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                    let _3 := and(/** @src 62:27016:27187  "(address asset, address oracle,, uint256 maxMovement, uint256 minPortfolioValue) =..." */ expr_component_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                    /// @src 62:27197:27391  "if (totalSpent > maxMovement) {..."
                    if /** @src 62:27201:27225  "totalSpent > maxMovement" */ gt(var_totalSpent, expr_component_3)
                    /// @src 62:27197:27391  "if (totalSpent > maxMovement) {..."
                    {
                        /// @src 62:27330:27365  "abi.encode(totalSpent, maxMovement)"
                        let expr_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:27330:27365  "abi.encode(totalSpent, maxMovement)"
                        let _4 := add(expr_mpos, 0x20)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(_4, var_totalSpent)
                        mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:27330:27365  "abi.encode(totalSpent, maxMovement)" */ expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_3)
                        /// @src 62:27330:27365  "abi.encode(totalSpent, maxMovement)"
                        mstore(expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                        /// @src 62:27330:27365  "abi.encode(totalSpent, maxMovement)"
                        finalize_allocation(expr_mpos, 96)
                        /// @src 62:27320:27366  "keccak256(abi.encode(totalSpent, maxMovement))"
                        fun_violate_31678(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _4, mload(/** @src 62:27320:27366  "keccak256(abi.encode(totalSpent, maxMovement))" */ expr_mpos)))
                    }
                    /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                    let _5 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                    mstore(_5, /** @src 62:709:733  "IERC20.transfer.selector" */ shl(224, 0x70a08231))
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    let _6 := and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_account, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ add(_5, 4), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _6)
                    /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                    let _7 := staticcall(gas(), _2, _5, 36, _5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                    /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                    if iszero(_7)
                    {
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let pos := mload(64)
                        returndatacopy(pos, /** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ returndatasize())
                        revert(pos, returndatasize())
                    }
                    /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                    let expr := /** @src -1:-1:-1 */ 0
                    /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                    if _7
                    {
                        let _8 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32
                        /// @src 62:27425:27457  "IERC20(asset).balanceOf(account)"
                        if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ returndatasize()) { _8 := returndatasize() }
                        finalize_allocation(_5, _8)
                        let value0 := /** @src -1:-1:-1 */ 0
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        if slt(sub(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ add(_5, _8), _5), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        {
                            revert(/** @src -1:-1:-1 */ 0, 0)
                        }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        value0 := mload(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ _5)
                        expr := value0
                    }
                    /// @src 62:27400:27457  "uint256 portfolioValue = IERC20(asset).balanceOf(account)"
                    let var_portfolioValue := expr
                    /// @src 62:27493:27520  "_yieldVaults(policy, asset)"
                    let expr_mpos_1 := fun_yieldVaults(var_policy_offset, _2)
                    /// @src 62:27535:27544  "uint256 i"
                    let var_i := /** @src -1:-1:-1 */ 0
                    /// @src 62:27535:27544  "uint256 i"
                    var_i := /** @src -1:-1:-1 */ 0
                    /// @src 62:27530:27701  "for (uint256 i; i < vaults.length; ++i) {..."
                    for { }
                    /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                    /// @src 62:27535:27544  "uint256 i"
                    {
                        /// @src 62:27565:27568  "++i"
                        var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:27565:27568  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                    }
                    /// @src 62:27565:27568  "++i"
                    {
                        /// @src 62:27546:27563  "i < vaults.length"
                        if iszero(lt(var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:27550:27563  "vaults.length" */ expr_mpos_1)))
                        /// @src 62:27546:27563  "i < vaults.length"
                        { break }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let cleaned := and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(/** @src 62:27609:27618  "vaults[i]" */ memory_array_index_access_address_dyn(expr_mpos_1, var_i)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                        /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                        let _9 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                        mstore(_9, /** @src 62:709:733  "IERC20.transfer.selector" */ shl(224, 0x70a08231))
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(/** @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)" */ add(_9, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 4), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _6)
                        /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                        let _10 := staticcall(gas(), cleaned, _9, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 36, /** @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)" */ _9, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                        if iszero(_10)
                        {
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            let pos_1 := mload(64)
                            returndatacopy(pos_1, /** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ returndatasize())
                            revert(pos_1, returndatasize())
                        }
                        /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                        let expr_1 := /** @src -1:-1:-1 */ 0
                        /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                        if _10
                        {
                            let _11 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32
                            /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                            if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _11, /** @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)" */ returndatasize()) { _11 := returndatasize() }
                            finalize_allocation(_9, _11)
                            let value0_1 := /** @src -1:-1:-1 */ 0
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            if slt(sub(/** @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)" */ add(_9, _11), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _9), 32)
                            {
                                revert(/** @src -1:-1:-1 */ 0, 0)
                            }
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            value0_1 := mload(_9)
                            /// @src 62:27602:27638  "IERC20(vaults[i]).balanceOf(account)"
                            expr_1 := value0_1
                        }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let cleaned_1 := and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(/** @src 62:27673:27682  "vaults[i]" */ memory_array_index_access_address_dyn(expr_mpos_1, var_i)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                        /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                        let _12 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                        mstore(_12, /** @src 62:709:733  "IERC20.transfer.selector" */ shl(227, 0x15d5220f))
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(/** @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])" */ add(_12, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 4), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ cleaned_1)
                        /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                        let _13 := staticcall(gas(), _3, _12, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 36, /** @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])" */ _12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                        if iszero(_13)
                        {
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            let pos_2 := mload(64)
                            returndatacopy(pos_2, /** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ returndatasize())
                            revert(pos_2, returndatasize())
                        }
                        /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                        let expr_2 := /** @src -1:-1:-1 */ 0
                        /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                        if _13
                        {
                            let _14 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32
                            /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                            if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _14, /** @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])" */ returndatasize()) { _14 := returndatasize() }
                            finalize_allocation(_12, _14)
                            let value0_2 := /** @src -1:-1:-1 */ 0
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            if slt(sub(/** @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])" */ add(_12, _14), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _12), 32)
                            {
                                revert(/** @src -1:-1:-1 */ 0, 0)
                            }
                            /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                            value0_2 := mload(_12)
                            /// @src 62:27641:27683  "IVaultPriceOracle(oracle).price(vaults[i])"
                            expr_2 := value0_2
                        }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let product := mul(expr_1, expr_2)
                        if iszero(or(iszero(expr_1), eq(expr_2, div(product, expr_1))))
                        {
                            /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                            mstore(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x4e487b71))
                            /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                            mstore(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 4, /** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ 0x11)
                            revert(/** @src -1:-1:-1 */ 0, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 36)
                        }
                        /// @src 62:27584:27690  "portfolioValue += IERC20(vaults[i]).balanceOf(account) * IVaultPriceOracle(oracle).price(vaults[i]) / 1e18"
                        let sum := /** @src -1:-1:-1 */ 0
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        sum := add(var_portfolioValue, div(product, /** @src 62:27686:27690  "1e18" */ 0x0de0b6b3a7640000))
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        if gt(var_portfolioValue, sum)
                        {
                            /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                            mstore(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x4e487b71))
                            /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                            mstore(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 4, /** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ 0x11)
                            revert(/** @src -1:-1:-1 */ 0, /** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 36)
                        }
                        /// @src 62:27584:27690  "portfolioValue += IERC20(vaults[i]).balanceOf(account) * IVaultPriceOracle(oracle).price(vaults[i]) / 1e18"
                        var_portfolioValue := sum
                    }
                    /// @src 62:27710:27939  "if (portfolioValue < minPortfolioValue) {..."
                    if /** @src 62:27714:27748  "portfolioValue < minPortfolioValue" */ lt(var_portfolioValue, expr_component_4)
                    /// @src 62:27710:27939  "if (portfolioValue < minPortfolioValue) {..."
                    {
                        /// @src 62:27868:27913  "abi.encode(portfolioValue, minPortfolioValue)"
                        let expr_mpos_2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:27868:27913  "abi.encode(portfolioValue, minPortfolioValue)"
                        let _15 := add(expr_mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(_15, var_portfolioValue)
                        mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:27868:27913  "abi.encode(portfolioValue, minPortfolioValue)" */ expr_mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_4)
                        /// @src 62:27868:27913  "abi.encode(portfolioValue, minPortfolioValue)"
                        mstore(expr_mpos_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                        /// @src 62:27868:27913  "abi.encode(portfolioValue, minPortfolioValue)"
                        finalize_allocation(expr_mpos_2, 96)
                        /// @src 62:27858:27914  "keccak256(abi.encode(portfolioValue, minPortfolioValue))"
                        let _16 := keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _15, mload(/** @src 62:27858:27914  "keccak256(abi.encode(portfolioValue, minPortfolioValue))" */ expr_mpos_2))
                        /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                        let _17 := /** @src -1:-1:-1 */ 0
                        /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                        mstore(/** @src -1:-1:-1 */ 0, /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ shl(224, 0x95e83831))
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        _17 := /** @src -1:-1:-1 */ 0
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        mstore(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 4, /** @src 62:27790:27840  "ICresnexIntentLockV2.ViolationCode.MinOutputNotMet" */ 2)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(/** @src 62:27425:27457  "IERC20(asset).balanceOf(account)" */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ _16)
                        /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                        revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
                    }
                    /// @src 62:15069:15076  "return;"
                    leave
                }
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src -1:-1:-1 */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src -1:-1:-1 */ 0
                /// @src 62:15095:15163  "if (policy.module != IntentTypesV2.PolicyModule.NftPurchase) return;"
                if /** @src 62:15099:15154  "policy.module != IntentTypesV2.PolicyModule.NftPurchase" */ iszero(eq(value, /** @src 62:15116:15154  "IntentTypesV2.PolicyModule.NftPurchase" */ 10))
                /// @src 62:15095:15163  "if (policy.module != IntentTypesV2.PolicyModule.NftPurchase) return;"
                {
                    /// @src 62:15156:15163  "return;"
                    leave
                }
                /// @src 62:15300:15317  "policy.moduleData"
                let expr_62409_offset, expr_62409_length := access_calldata_tail_bytes_calldata(var_policy_offset, add(var_policy_offset, 160))
                /// @src 62:15276:15444  "abi.decode(..."
                let expr_component_5, expr_component_6, expr_component_7, expr_component_8, expr_component_9, expr_component_10, expr_component_11, expr_62435_component, expr_component_12, expr_component_13, expr_component_14, expr_component_15 := abi_decode_address_payablet_address_payablet_uint256t_bytes32t_address_payablet_uint256t_address_payablet_uint256t_uint8t_address_payablet_uint256t_bool(expr_62409_offset, add(expr_62409_offset, expr_62409_length))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                let _18 := and(/** @src 62:15172:15444  "(, address collection, uint256 tokenId,,,, address recipient, uint256 minQuantity, uint8 standard,,,) = abi.decode(..." */ expr_component_6, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                let _19 := and(/** @src 62:15172:15444  "(, address collection, uint256 tokenId,,,, address recipient, uint256 minQuantity, uint8 standard,,,) = abi.decode(..." */ expr_component_11, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                /// @src 62:15454:16441  "if (standard == 1) {..."
                switch /** @src 62:15458:15471  "standard == 1" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:15458:15471  "standard == 1" */ expr_component_12, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0xff), 1)
                case /** @src 62:15454:16441  "if (standard == 1) {..." */ 0 {
                    /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                    let _20 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                    mstore(_20, /** @src 62:709:733  "IERC20.transfer.selector" */ shl(225, 8317639))
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(/** @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)" */ add(_20, 4), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _19)
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)" */ _20, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_7)
                    /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                    let _21 := staticcall(gas(), _18, _20, 68, _20, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                    /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                    if iszero(_21)
                    {
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let pos_3 := mload(64)
                        returndatacopy(pos_3, /** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ returndatasize())
                        revert(pos_3, returndatasize())
                    }
                    /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                    let expr_3 := /** @src -1:-1:-1 */ 0
                    /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                    if _21
                    {
                        let _22 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32
                        /// @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)"
                        if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32, /** @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)" */ returndatasize()) { _22 := returndatasize() }
                        finalize_allocation(_20, _22)
                        let value0_3 := /** @src -1:-1:-1 */ 0
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        if slt(sub(/** @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)" */ add(_20, _22), _20), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        {
                            revert(/** @src -1:-1:-1 */ 0, 0)
                        }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        value0_3 := mload(/** @src 62:16122:16172  "IERC1155(collection).balanceOf(recipient, tokenId)" */ _20)
                        expr_3 := value0_3
                    }
                    /// @src 62:16186:16431  "if (quantity < minQuantity) {..."
                    if /** @src 62:16190:16212  "quantity < minQuantity" */ lt(expr_3, expr_62435_component)
                    /// @src 62:16186:16431  "if (quantity < minQuantity) {..."
                    {
                        /// @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)"
                        let expr_62513_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)"
                        let _23 := add(expr_62513_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(_23, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _18)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)" */ expr_62513_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_7)
                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)" */ expr_62513_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_3)
                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)" */ expr_62513_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 128), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_62435_component)
                        /// @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)"
                        mstore(expr_62513_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 128)
                        /// @src 62:16343:16397  "abi.encode(collection, tokenId, quantity, minQuantity)"
                        finalize_allocation(expr_62513_mpos, /** @src 62:15300:15317  "policy.moduleData" */ 160)
                        /// @src 62:16333:16398  "keccak256(abi.encode(collection, tokenId, quantity, minQuantity))"
                        fun_violate_31668(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _23, mload(/** @src 62:16333:16398  "keccak256(abi.encode(collection, tokenId, quantity, minQuantity))" */ expr_62513_mpos)))
                    }
                }
                default /// @src 62:15454:16441  "if (standard == 1) {..."
                {
                    /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                    let _24 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                    mstore(_24, /** @src 62:709:733  "IERC20.transfer.selector" */ shl(225, 0x31a9108f))
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(/** @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)" */ add(_24, 4), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_7)
                    /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                    let trySuccessCondition := staticcall(gas(), _18, _24, 36, _24, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                    /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                    let expr_4 := /** @src -1:-1:-1 */ 0
                    /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                    if trySuccessCondition
                    {
                        let _25 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32
                        /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                        if gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32, /** @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)" */ returndatasize()) { _25 := returndatasize() }
                        finalize_allocation(_24, _25)
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        if slt(sub(/** @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)" */ add(_24, _25), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _24), 32)
                        {
                            revert(/** @src -1:-1:-1 */ 0, 0)
                        }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let value_1 := mload(_24)
                        if iszero(eq(value_1, and(value_1, sub(shl(160, 1), 1))))
                        {
                            revert(/** @src -1:-1:-1 */ 0, 0)
                        }
                        /// @src 62:15491:15527  "IERC721(collection).ownerOf(tokenId)"
                        expr_4 := value_1
                    }
                    /// @src 62:15487:16073  "try IERC721(collection).ownerOf(tokenId) returns (address currentOwner) {..."
                    switch iszero(trySuccessCondition)
                    case 0 {
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let _26 := and(/** @src 62:15581:15606  "currentOwner != recipient" */ expr_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                        /// @src 62:15577:15847  "if (currentOwner != recipient) {..."
                        if /** @src 62:15581:15606  "currentOwner != recipient" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _26, _19))
                        /// @src 62:15577:15847  "if (currentOwner != recipient) {..."
                        {
                            /// @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)"
                            let expr_62463_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                            /// @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)"
                            let _27 := add(expr_62463_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                            /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                            mstore(_27, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _18)
                            /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)" */ expr_62463_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_7)
                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)" */ expr_62463_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96), _26)
                            /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                            mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)" */ expr_62463_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 128), _19)
                            /// @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)"
                            mstore(expr_62463_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 128)
                            /// @src 62:15749:15805  "abi.encode(collection, tokenId, currentOwner, recipient)"
                            finalize_allocation(expr_62463_mpos, /** @src 62:15300:15317  "policy.moduleData" */ 160)
                            /// @src 62:15739:15806  "keccak256(abi.encode(collection, tokenId, currentOwner, recipient))"
                            fun_violate_31668(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _27, mload(/** @src 62:15739:15806  "keccak256(abi.encode(collection, tokenId, currentOwner, recipient))" */ expr_62463_mpos)))
                        }
                    }
                    default /// @src 62:15487:16073  "try IERC721(collection).ownerOf(tokenId) returns (address currentOwner) {..."
                    {
                        /// @src 62:15997:16039  "abi.encode(collection, tokenId, recipient)"
                        let expr_62481_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:15997:16039  "abi.encode(collection, tokenId, recipient)"
                        let _28 := add(expr_62481_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 32)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(_28, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _18)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:15997:16039  "abi.encode(collection, tokenId, recipient)" */ expr_62481_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_component_7)
                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:15997:16039  "abi.encode(collection, tokenId, recipient)" */ expr_62481_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96), _19)
                        /// @src 62:15997:16039  "abi.encode(collection, tokenId, recipient)"
                        mstore(expr_62481_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                        /// @src 62:15997:16039  "abi.encode(collection, tokenId, recipient)"
                        finalize_allocation(expr_62481_mpos, 128)
                        /// @src 62:15987:16040  "keccak256(abi.encode(collection, tokenId, recipient))"
                        fun_violate_31668(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _28, mload(/** @src 62:15987:16040  "keccak256(abi.encode(collection, tokenId, recipient))" */ expr_62481_mpos)))
                    }
                }
            }
            /// @ast-id 65345 @src 62:42020:42165  "function _violate(ICresnexIntentLockV2.ViolationCode code, bytes32 evidence) private pure {..."
            function fun_violate_31638(var_evidence)
            {
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                let _1 := 0
                mstore(0, shl(224, 0x95e83831))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(/** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 4, /** @src 62:14438:14476  "IntentTypesV2.PolicyModule.NftPurchase" */ 10)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_evidence)
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
            }
            /// @ast-id 65345 @src 62:42020:42165  "function _violate(ICresnexIntentLockV2.ViolationCode code, bytes32 evidence) private pure {..."
            function fun_violate(var_evidence)
            {
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                let _1 := 0
                mstore(0, shl(224, 0x95e83831))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(/** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 5)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_evidence)
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
            }
            /// @ast-id 65345 @src 62:42020:42165  "function _violate(ICresnexIntentLockV2.ViolationCode code, bytes32 evidence) private pure {..."
            function fun_violate_31665(var_evidence)
            {
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                let _1 := 0
                mstore(0, shl(224, 0x95e83831))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(4, 4)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_evidence)
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
            }
            /// @ast-id 65345 @src 62:42020:42165  "function _violate(ICresnexIntentLockV2.ViolationCode code, bytes32 evidence) private pure {..."
            function fun_violate_31668(var_evidence)
            {
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                let _1 := 0
                mstore(0, shl(224, 0x95e83831))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(/** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 4, /** @src 62:31843:31892  "ICresnexIntentLockV2.ViolationCode.NftNotReceived" */ 8)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_evidence)
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
            }
            /// @ast-id 65345 @src 62:42020:42165  "function _violate(ICresnexIntentLockV2.ViolationCode code, bytes32 evidence) private pure {..."
            function fun_violate_31677(var_evidence)
            {
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                let _1 := 0
                mstore(0, shl(224, 0x95e83831))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(/** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 4, /** @src 62:13509:13541  "IntentTypesV2.PolicyModule.Batch" */ 3)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_evidence)
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
            }
            /// @ast-id 65345 @src 62:42020:42165  "function _violate(ICresnexIntentLockV2.ViolationCode code, bytes32 evidence) private pure {..."
            function fun_violate_31678(var_evidence)
            {
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                let _1 := 0
                mstore(0, shl(224, 0x95e83831))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                _1 := /** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 0
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                mstore(/** @src 62:42127:42158  "PolicyViolation(code, evidence)" */ 4, /** @src 62:12892:12923  "IntentTypesV2.PolicyModule.Swap" */ 1)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 36, /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_evidence)
                /// @src 62:42127:42158  "PolicyViolation(code, evidence)"
                revert(/** @src -1:-1:-1 */ 0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 68)
            }
            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
            function abi_encode_uint256_uint256_uint256(headStart, value0, value1, value2) -> tail
            {
                tail := add(headStart, 96)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(headStart, value0)
                mstore(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(headStart, 32), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value1)
                mstore(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(headStart, 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value2)
            }
            /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
            function abi_encode_address_address(headStart, value0, value1) -> tail
            {
                tail := add(headStart, 64)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(headStart, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(headStart, 32), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
            }
            /// @src 62:782:805  "IERC20.approve.selector"
            function abi_decode_address_payablet_uint256(headStart, dataEnd) -> value0, value1
            {
                if slt(sub(dataEnd, headStart), 64)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:782:805  "IERC20.approve.selector"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:782:805  "IERC20.approve.selector" */ headStart)
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:782:805  "IERC20.approve.selector" */ add(headStart, 32))
            }
            function abi_encode_address_uint256_uint256(headStart, value0, value1, value2) -> tail
            {
                tail := add(headStart, 96)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(headStart, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(/** @src 62:782:805  "IERC20.approve.selector" */ add(headStart, 32), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value1)
                mstore(/** @src 62:782:805  "IERC20.approve.selector" */ add(headStart, 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value2)
            }
            /// @src 62:782:805  "IERC20.approve.selector"
            function abi_encode_uint256_address(headStart, value0, value1) -> tail
            {
                tail := add(headStart, 64)
                /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                mstore(headStart, value0)
                mstore(/** @src 62:782:805  "IERC20.approve.selector" */ add(headStart, 32), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ value1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
            }
            /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
            function increment_uint256(value) -> ret
            {
                if eq(value, not(0))
                {
                    mstore(0, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0x4e487b71))
                    /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                    mstore(4, 0x11)
                    revert(0, 0x24)
                }
                ret := add(value, 1)
            }
            /// @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))"
            function abi_decode_uint256t_address_payablet_address_payable(headStart, dataEnd) -> value0, value1, value2
            {
                if slt(sub(dataEnd, headStart), 96)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(headStart)
                /// @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))"
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))" */ add(headStart, 32))
                value2 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))" */ add(headStart, 64))
            }
            function abi_decode_uint256t_address_payable(headStart, dataEnd) -> value0, value1
            {
                if slt(sub(dataEnd, headStart), 64)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(0, 0)
                }
                /// @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))"
                value0 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(headStart)
                /// @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))"
                value1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_address_payable(/** @src 62:949:1003  "bytes4(keccak256(\"withdraw(uint256,address,address)\"))" */ add(headStart, 32))
            }
            /// @ast-id 62734 @src 62:16453:18124  "function _validateTransfer(IntentTypesV2.ExecutionCall[] calldata calls, IntentTypesV2.Policy calldata policy)..."
            function fun_validateTransfer(var_calls_offset, var_calls_length, var_policy_62529_offset)
            {
                /// @src 62:16738:16755  "policy.moduleData"
                let _1 := add(var_policy_62529_offset, 160)
                let expr_62547_offset, expr_62547_length := access_calldata_tail_bytes_calldata(var_policy_62529_offset, _1)
                /// @src 62:16727:16808  "abi.decode(policy.moduleData, (address, address, uint256, bool, address, bytes4))"
                let expr_62561_component, expr_62561_component_1, expr_62561_component_2, expr_62561_component_3, expr_62561_component_4, expr_62561_component_5 := abi_decode_address_payablet_address_payablet_uint256t_boolt_address_payablet_bytes4(expr_62547_offset, add(expr_62547_offset, expr_62547_length))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                let _2 := and(/** @src 62:16607:16808  "(address token, address recipient, uint256 maximum, bool nativeTransfer, address target, bytes4 selector) =..." */ expr_62561_component, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                let _3 := and(/** @src 62:16607:16808  "(address token, address recipient, uint256 maximum, bool nativeTransfer, address target, bytes4 selector) =..." */ expr_62561_component_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                let _4 := and(/** @src 62:16607:16808  "(address token, address recipient, uint256 maximum, bool nativeTransfer, address target, bytes4 selector) =..." */ expr_62561_component_4, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                /// @src 62:16822:16839  "calls.length != 1"
                let _5 := eq(var_calls_length, /** @src 62:16838:16839  "1" */ 0x01)
                /// @src 62:16822:16868  "calls.length != 1 || calls[0].target != target"
                let expr := /** @src 62:16822:16839  "calls.length != 1" */ iszero(_5)
                /// @src 62:16822:16868  "calls.length != 1 || calls[0].target != target"
                if _5
                {
                    expr := /** @src 62:16843:16868  "calls[0].target != target" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:16843:16858  "calls[0].target" */ read_from_calldatat_address(/** @src 62:16843:16851  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), _4))
                }
                /// @src 62:16818:16986  "if (calls.length != 1 || calls[0].target != target) {..."
                if expr
                {
                    /// @src 62:16956:16973  "policy.moduleData"
                    let expr_62580_offset, expr_62580_length := access_calldata_tail_bytes_calldata(var_policy_62529_offset, _1)
                    /// @src 62:16946:16974  "keccak256(policy.moduleData)"
                    let _939_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:16946:16974  "keccak256(policy.moduleData)" */ expr_62580_offset, expr_62580_length, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                    /// @src 62:16946:16974  "keccak256(policy.moduleData)"
                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:16946:16974  "keccak256(policy.moduleData)" */ _939_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:16946:16974  "keccak256(policy.moduleData)" */ _939_mpos)))
                }
                /// @src 62:16995:17344  "if (nativeTransfer) {..."
                if expr_62561_component_3
                {
                    /// @src 62:17033:17052  "token != address(0)"
                    let _6 := iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _2)
                    /// @src 62:17033:17075  "token != address(0) || target != recipient"
                    let expr_1 := /** @src 62:17033:17052  "token != address(0)" */ iszero(_6)
                    /// @src 62:17033:17075  "token != address(0) || target != recipient"
                    if _6
                    {
                        expr_1 := /** @src 62:17056:17075  "target != recipient" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _4, _3))
                    }
                    /// @src 62:17033:17103  "token != address(0) || target != recipient || calls[0].value > maximum"
                    let expr_2 := expr_1
                    if iszero(expr_1)
                    {
                        expr_2 := /** @src 62:17079:17103  "calls[0].value > maximum" */ gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:17079:17093  "calls[0].value" */ add(/** @src 62:17079:17087  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length), /** @src 62:17079:17093  "calls[0].value" */ 32)), /** @src 62:17079:17103  "calls[0].value > maximum" */ expr_62561_component_2)
                    }
                    /// @src 62:17033:17132  "token != address(0) || target != recipient || calls[0].value > maximum || calls[0].data.length != 0"
                    let expr_3 := expr_2
                    if iszero(expr_2)
                    {
                        /// @src 62:17107:17115  "calls[0]"
                        let expr_62606_offset := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length)
                        /// @src 62:17107:17120  "calls[0].data"
                        let expr_62607_offset, expr_62607_length := access_calldata_tail_bytes_calldata(expr_62606_offset, add(expr_62606_offset, 64))
                        /// @src 62:17033:17132  "token != address(0) || target != recipient || calls[0].value > maximum || calls[0].data.length != 0"
                        expr_3 := /** @src 62:17107:17132  "calls[0].data.length != 0" */ iszero(iszero(/** @src 62:17107:17127  "calls[0].data.length" */ expr_62607_length))
                    }
                    /// @src 62:17029:17314  "if (token != address(0) || target != recipient || calls[0].value > maximum || calls[0].data.length != 0) {..."
                    if expr_3
                    {
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let value := calldataload(/** @src 62:17256:17270  "calls[0].value" */ add(/** @src 62:17256:17264  "calls[0]" */ calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length), /** @src 62:17256:17270  "calls[0].value" */ 32))
                        /// @src 62:17245:17280  "abi.encode(calls[0].value, maximum)"
                        let expr_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:17245:17280  "abi.encode(calls[0].value, maximum)"
                        let _7 := add(expr_mpos, /** @src 62:17256:17270  "calls[0].value" */ 32)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(_7, value)
                        mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:17245:17280  "abi.encode(calls[0].value, maximum)" */ expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_62561_component_2)
                        /// @src 62:17245:17280  "abi.encode(calls[0].value, maximum)"
                        mstore(expr_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                        /// @src 62:17245:17280  "abi.encode(calls[0].value, maximum)"
                        finalize_allocation(expr_mpos, 96)
                        /// @src 62:17235:17281  "keccak256(abi.encode(calls[0].value, maximum))"
                        fun_violate_31678(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _7, mload(/** @src 62:17235:17281  "keccak256(abi.encode(calls[0].value, maximum))" */ expr_mpos)))
                    }
                    /// @src 62:17327:17334  "return;"
                    leave
                }
                /// @src 62:17370:17408  "token == address(0) || target != token"
                let expr_4 := /** @src 62:17370:17389  "token == address(0)" */ iszero(_2)
                /// @src 62:17370:17408  "token == address(0) || target != token"
                if iszero(expr_4)
                {
                    expr_4 := /** @src 62:17393:17408  "target != token" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _4, /** @src 62:17393:17408  "target != token" */ _2))
                }
                /// @src 62:17370:17441  "token == address(0) || target != token || selector != TRANSFER_SELECTOR"
                let expr_5 := expr_4
                if iszero(expr_4)
                {
                    expr_5 := /** @src 62:17412:17441  "selector != TRANSFER_SELECTOR" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:17412:17441  "selector != TRANSFER_SELECTOR" */ expr_62561_component_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), /** @src 62:709:733  "IERC20.transfer.selector" */ shl(224, 0xa9059cbb)))
                }
                /// @src 62:17370:17471  "token == address(0) || target != token || selector != TRANSFER_SELECTOR || calls[0].data.length != 68"
                let expr_6 := expr_5
                if iszero(expr_5)
                {
                    /// @src 62:17445:17453  "calls[0]"
                    let expr_62649_offset := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length)
                    /// @src 62:17445:17458  "calls[0].data"
                    let expr_62650_offset, expr_62650_length := access_calldata_tail_bytes_calldata(expr_62649_offset, add(expr_62649_offset, 64))
                    /// @src 62:17370:17471  "token == address(0) || target != token || selector != TRANSFER_SELECTOR || calls[0].data.length != 68"
                    expr_6 := /** @src 62:17445:17471  "calls[0].data.length != 68" */ iszero(eq(expr_62650_length, /** @src 62:17469:17471  "68" */ 0x44))
                }
                /// @src 62:17370:17527  "token == address(0) || target != token || selector != TRANSFER_SELECTOR || calls[0].data.length != 68..."
                let expr_7 := expr_6
                if iszero(expr_6)
                {
                    /// @src 62:17501:17509  "calls[0]"
                    let expr_62658_offset := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length)
                    /// @src 62:17501:17514  "calls[0].data"
                    let expr_62659_offset, expr_62659_length := access_calldata_tail_bytes_calldata(expr_62658_offset, add(expr_62658_offset, 64))
                    /// @src 62:17491:17515  "_selector(calls[0].data)"
                    let var_selector := /** @src 62:17387:17388  "0" */ 0x00
                    /// @src 62:41893:41908  "bytes4 selector"
                    var_selector := /** @src 62:17387:17388  "0" */ 0x00
                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                    if /** @src 62:41924:41940  "data.length >= 4" */ iszero(lt(expr_62659_length, /** @src 62:41939:41940  "4" */ 0x04))
                    /// @src 62:41920:42008  "if (data.length >= 4) assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                    {
                        /// @src 62:41942:42008  "assembly (\"memory-safe\") { selector := calldataload(data.offset) }"
                        var_selector := calldataload(expr_62659_offset)
                    }
                    /// @src 62:17370:17527  "token == address(0) || target != token || selector != TRANSFER_SELECTOR || calls[0].data.length != 68..."
                    expr_7 := /** @src 62:17491:17527  "_selector(calls[0].data) != selector" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:17491:17527  "_selector(calls[0].data) != selector" */ var_selector, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff)), and(/** @src 62:17491:17527  "_selector(calls[0].data) != selector" */ expr_62561_component_5, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ shl(224, 0xffffffff))))
                }
                /// @src 62:17353:17650  "if (..."
                if expr_7
                {
                    /// @src 62:17624:17632  "calls[0]"
                    let expr_62671_offset := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length)
                    /// @src 62:17624:17637  "calls[0].data"
                    let expr_62672_offset, expr_62672_length := access_calldata_tail_bytes_calldata(expr_62671_offset, add(expr_62671_offset, 64))
                    /// @src 62:17614:17638  "keccak256(calls[0].data)"
                    let _965_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ abi_decode_available_length_bytes(/** @src 62:17614:17638  "keccak256(calls[0].data)" */ expr_62672_offset, expr_62672_length, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize())
                    /// @src 62:17614:17638  "keccak256(calls[0].data)"
                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:17614:17638  "keccak256(calls[0].data)" */ _965_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0x20), mload(/** @src 62:17614:17638  "keccak256(calls[0].data)" */ _965_mpos)))
                }
                /// @src 62:17714:17722  "calls[0]"
                let expr_62686_offset := calldata_array_index_access_struct_ExecutionCall_calldata_dyn_calldata_31639(var_calls_offset, var_calls_length)
                /// @src 62:17714:17727  "calls[0].data"
                let expr_62687_offset, expr_62687_length := access_calldata_tail_bytes_calldata(expr_62686_offset, add(expr_62686_offset, 64))
                /// @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))"
                if gt(/** @src 62:17728:17729  "4" */ 0x04, /** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_62687_length)
                {
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    revert(/** @src 62:17387:17388  "0" */ 0x00, 0x00)
                }
                /// @src 62:17703:17752  "abi.decode(calls[0].data[4:], (address, uint256))"
                let expr_62695_component, expr_62695_component_1 := abi_decode_address_payablet_uint256(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ add(expr_62687_offset, /** @src 62:17728:17729  "4" */ 0x04), /** @src 62:17703:17752  "abi.decode(calls[0].data[4:], (address, uint256))" */ add(/** @src 62:1520:1556  "bytes4(keccak256(\"setPaused(bool)\"))" */ expr_62687_offset, expr_62687_length))
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                let _8 := and(/** @src 62:17659:17752  "(address actualRecipient, uint256 amount) = abi.decode(calls[0].data[4:], (address, uint256))" */ expr_62695_component, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                /// @src 62:17762:17961  "if (actualRecipient != recipient) {..."
                if /** @src 62:17766:17794  "actualRecipient != recipient" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _8, _3))
                /// @src 62:17762:17961  "if (actualRecipient != recipient) {..."
                {
                    /// @src 62:17897:17935  "abi.encode(actualRecipient, recipient)"
                    let expr_62709_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:17714:17727  "calls[0].data" */ 64)
                    /// @src 62:17897:17935  "abi.encode(actualRecipient, recipient)"
                    let _9 := add(expr_62709_mpos, 0x20)
                    let _10 := sub(abi_encode_address_address(_9, _8, _3), expr_62709_mpos)
                    mstore(expr_62709_mpos, add(_10, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                    /// @src 62:17897:17935  "abi.encode(actualRecipient, recipient)"
                    finalize_allocation(expr_62709_mpos, _10)
                    /// @src 62:17887:17936  "keccak256(abi.encode(actualRecipient, recipient))"
                    fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _9, mload(/** @src 62:17887:17936  "keccak256(abi.encode(actualRecipient, recipient))" */ expr_62709_mpos)))
                }
                /// @src 62:17970:18118  "if (amount > maximum) {..."
                if /** @src 62:17974:17990  "amount > maximum" */ gt(expr_62695_component_1, expr_62561_component_2)
                /// @src 62:17970:18118  "if (amount > maximum) {..."
                {
                    /// @src 62:18078:18105  "abi.encode(amount, maximum)"
                    let expr_62727_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:17714:17727  "calls[0].data" */ 64)
                    /// @src 62:18078:18105  "abi.encode(amount, maximum)"
                    let _11 := add(expr_62727_mpos, 0x20)
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(_11, expr_62695_component_1)
                    mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:18078:18105  "abi.encode(amount, maximum)" */ expr_62727_mpos, /** @src 62:17714:17727  "calls[0].data" */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr_62561_component_2)
                    /// @src 62:18078:18105  "abi.encode(amount, maximum)"
                    mstore(expr_62727_mpos, /** @src 62:17714:17727  "calls[0].data" */ 64)
                    /// @src 62:18078:18105  "abi.encode(amount, maximum)"
                    finalize_allocation(expr_62727_mpos, 96)
                    /// @src 62:18068:18106  "keccak256(abi.encode(amount, maximum))"
                    fun_violate_31678(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _11, mload(/** @src 62:18068:18106  "keccak256(abi.encode(amount, maximum))" */ expr_62727_mpos)))
                }
            }
            /// @ast-id 65061 @src 62:39449:40023  "function _hasAsset(..."
            function fun_hasAsset_31712(var_policy_offset, var_token, var_maximum, var_recipient) -> var
            {
                /// @src 62:39670:39679  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:39670:39679  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:39665:39995  "for (uint256 i; i < policy.assets.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:39670:39679  "uint256 i"
                {
                    /// @src 62:39707:39710  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:39707:39710  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:39707:39710  "++i"
                {
                    /// @src 62:39685:39698  "policy.assets"
                    let _1 := add(var_policy_offset, 32)
                    let expr_offset, expr_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:39681:39705  "i < policy.assets.length"
                    if iszero(lt(var_i, /** @src 62:39685:39705  "policy.assets.length" */ expr_length))
                    /// @src 62:39681:39705  "i < policy.assets.length"
                    { break }
                    /// @src 62:39772:39785  "policy.assets"
                    let expr_offset_1, expr_length_1 := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:39772:39788  "policy.assets[i]"
                    let expr_offset_2 := calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_offset_1, expr_length_1, var_i)
                    /// @src 62:39823:39833  "item.token"
                    let expr := read_from_calldatat_address(expr_offset_2)
                    /// @src 62:39823:39870  "item.token == token && item.maxSpend <= maximum"
                    let expr_1 := /** @src 62:39823:39842  "item.token == token" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:39823:39842  "item.token == token" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:39823:39842  "item.token == token" */ var_token, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:39823:39870  "item.token == token && item.maxSpend <= maximum"
                    if expr_1
                    {
                        expr_1 := /** @src 62:39846:39870  "item.maxSpend <= maximum" */ iszero(gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:39846:39859  "item.maxSpend" */ add(expr_offset_2, /** @src 62:39685:39698  "policy.assets" */ 32)), /** @src 62:39846:39870  "item.maxSpend <= maximum" */ var_maximum))
                    }
                    /// @src 62:39823:39901  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient"
                    let expr_2 := expr_1
                    if expr_1
                    {
                        /// @src 62:39874:39888  "item.recipient"
                        let expr_3 := read_from_calldatat_address(add(expr_offset_2, 64))
                        /// @src 62:39823:39901  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient"
                        expr_2 := /** @src 62:39874:39901  "item.recipient == recipient" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:39874:39901  "item.recipient == recipient" */ expr_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:39874:39901  "item.recipient == recipient" */ var_recipient, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    }
                    /// @src 62:39823:39958  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient..."
                    let expr_4 := expr_2
                    if expr_2
                    {
                        expr_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                    }
                    /// @src 62:39802:39984  "if (..."
                    if expr_4
                    {
                        /// @src 62:39973:39984  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:39973:39984  "return true"
                        leave
                    }
                }
                /// @src 62:40004:40016  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            /// @ast-id 65061 @src 62:39449:40023  "function _hasAsset(..."
            function fun_hasAsset(var_policy_offset, var_token, var_recipient) -> var
            {
                /// @src 62:39670:39679  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:39670:39679  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:39665:39995  "for (uint256 i; i < policy.assets.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:39670:39679  "uint256 i"
                {
                    /// @src 62:39707:39710  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:39707:39710  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:39707:39710  "++i"
                {
                    /// @src 62:39685:39698  "policy.assets"
                    let _1 := add(var_policy_offset, 32)
                    let expr_offset, expr_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:39681:39705  "i < policy.assets.length"
                    if iszero(lt(var_i, /** @src 62:39685:39705  "policy.assets.length" */ expr_length))
                    /// @src 62:39681:39705  "i < policy.assets.length"
                    { break }
                    /// @src 62:39772:39785  "policy.assets"
                    let expr_offset_1, expr_length_1 := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:39772:39788  "policy.assets[i]"
                    let expr_offset_2 := calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_offset_1, expr_length_1, var_i)
                    /// @src 62:39823:39833  "item.token"
                    let expr := read_from_calldatat_address(expr_offset_2)
                    /// @src 62:39823:39870  "item.token == token && item.maxSpend <= maximum"
                    let expr_1 := /** @src 62:39823:39842  "item.token == token" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:39823:39842  "item.token == token" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:39823:39842  "item.token == token" */ var_token, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:39823:39870  "item.token == token && item.maxSpend <= maximum"
                    if expr_1
                    {
                        expr_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                    }
                    /// @src 62:39823:39901  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient"
                    let expr_2 := expr_1
                    if expr_1
                    {
                        /// @src 62:39874:39888  "item.recipient"
                        let expr_3 := read_from_calldatat_address(add(expr_offset_2, 64))
                        /// @src 62:39823:39901  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient"
                        expr_2 := /** @src 62:39874:39901  "item.recipient == recipient" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:39874:39901  "item.recipient == recipient" */ expr_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:39874:39901  "item.recipient == recipient" */ var_recipient, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    }
                    /// @src 62:39823:39958  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient..."
                    let expr_4 := expr_2
                    if expr_2
                    {
                        expr_4 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                    }
                    /// @src 62:39802:39984  "if (..."
                    if expr_4
                    {
                        /// @src 62:39973:39984  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:39973:39984  "return true"
                        leave
                    }
                }
                /// @src 62:40004:40016  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            /// @ast-id 65061 @src 62:39449:40023  "function _hasAsset(..."
            function fun_hasAsset_31718(var_policy_offset, var_token, var_recipient, var_minimumReceive) -> var
            {
                /// @src 62:39670:39679  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:39670:39679  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:39665:39995  "for (uint256 i; i < policy.assets.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:39670:39679  "uint256 i"
                {
                    /// @src 62:39707:39710  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:39707:39710  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:39707:39710  "++i"
                {
                    /// @src 62:39685:39698  "policy.assets"
                    let _1 := add(var_policy_offset, 32)
                    let expr_offset, expr_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:39681:39705  "i < policy.assets.length"
                    if iszero(lt(var_i, /** @src 62:39685:39705  "policy.assets.length" */ expr_length))
                    /// @src 62:39681:39705  "i < policy.assets.length"
                    { break }
                    /// @src 62:39772:39785  "policy.assets"
                    let expr_offset_1, expr_length_1 := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:39772:39788  "policy.assets[i]"
                    let expr_offset_2 := calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_offset_1, expr_length_1, var_i)
                    /// @src 62:39823:39833  "item.token"
                    let expr := read_from_calldatat_address(expr_offset_2)
                    /// @src 62:39823:39870  "item.token == token && item.maxSpend <= maximum"
                    let expr_1 := /** @src 62:39823:39842  "item.token == token" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:39823:39842  "item.token == token" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:39823:39842  "item.token == token" */ var_token, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:39823:39870  "item.token == token && item.maxSpend <= maximum"
                    if expr_1
                    {
                        expr_1 := /** @src 62:39846:39870  "item.maxSpend <= maximum" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:39846:39859  "item.maxSpend" */ add(expr_offset_2, /** @src 62:39685:39698  "policy.assets" */ 32)))
                    }
                    /// @src 62:39823:39901  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient"
                    let expr_2 := expr_1
                    if expr_1
                    {
                        /// @src 62:39874:39888  "item.recipient"
                        let expr_3 := read_from_calldatat_address(add(expr_offset_2, 64))
                        /// @src 62:39823:39901  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient"
                        expr_2 := /** @src 62:39874:39901  "item.recipient == recipient" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:39874:39901  "item.recipient == recipient" */ expr_3, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:39874:39901  "item.recipient == recipient" */ var_recipient, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    }
                    /// @src 62:39823:39958  "item.token == token && item.maxSpend <= maximum && item.recipient == recipient..."
                    let expr_4 := expr_2
                    if expr_2
                    {
                        expr_4 := /** @src 62:39925:39958  "item.minReceive >= minimumReceive" */ iszero(lt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:39925:39940  "item.minReceive" */ add(expr_offset_2, 96)), /** @src 62:39925:39958  "item.minReceive >= minimumReceive" */ var_minimumReceive))
                    }
                    /// @src 62:39802:39984  "if (..."
                    if expr_4
                    {
                        /// @src 62:39973:39984  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:39973:39984  "return true"
                        leave
                    }
                }
                /// @src 62:40004:40016  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            function array_allocation_size_array_address_dyn(length) -> size
            {
                if gt(length, 0xffffffffffffffff)
                {
                    mstore(0, shl(224, 0x4e487b71))
                    mstore(4, 0x41)
                    revert(0, 0x24)
                }
                size := add(shl(5, length), 0x20)
            }
            /// @ast-id 65236 @src 62:40763:41290  "function _yieldVaults(IntentTypesV2.Policy calldata policy, address asset)..."
            function fun_yieldVaults(var_policy_65157_offset, var_asset) -> var_vaults_mpos
            {
                /// @src 62:40923:40936  "uint256 count"
                let var_count := /** @src -1:-1:-1 */ 0
                /// @src 62:40923:40936  "uint256 count"
                var_count := /** @src -1:-1:-1 */ 0
                /// @src 62:40951:40960  "uint256 i"
                let var_i := /** @src -1:-1:-1 */ 0
                /// @src 62:40951:40960  "uint256 i"
                var_i := /** @src -1:-1:-1 */ 0
                /// @src 62:40946:41062  "for (uint256 i; i < policy.assets.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:40951:40960  "uint256 i"
                {
                    /// @src 62:40988:40991  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:40988:40991  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:40988:40991  "++i"
                {
                    /// @src 62:40966:40979  "policy.assets"
                    let _1 := add(var_policy_65157_offset, 32)
                    let expr_65173_offset, expr_65173_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65157_offset, _1)
                    /// @src 62:40962:40986  "i < policy.assets.length"
                    if iszero(lt(var_i, /** @src 62:40966:40986  "policy.assets.length" */ expr_65173_length))
                    /// @src 62:40962:40986  "i < policy.assets.length"
                    { break }
                    /// @src 62:41011:41024  "policy.assets"
                    let expr_65180_offset, expr_65180_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65157_offset, _1)
                    /// @src 62:41011:41033  "policy.assets[i].token"
                    let expr := read_from_calldatat_address(/** @src 62:41011:41027  "policy.assets[i]" */ calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_65180_offset, expr_65180_length, var_i))
                    /// @src 62:41007:41051  "if (policy.assets[i].token != asset) ++count"
                    if /** @src 62:41011:41042  "policy.assets[i].token != asset" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:41011:41042  "policy.assets[i].token != asset" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:41011:41042  "policy.assets[i].token != asset" */ var_asset, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                    /// @src 62:41007:41051  "if (policy.assets[i].token != asset) ++count"
                    {
                        /// @src 62:41044:41051  "++count"
                        var_count := increment_uint256(var_count)
                    }
                }
                /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                let _2 := array_allocation_size_array_address_dyn(var_count)
                let memPtr := mload(64)
                finalize_allocation(memPtr, _2)
                mstore(memPtr, var_count)
                calldatacopy(add(memPtr, /** @src 62:40966:40979  "policy.assets" */ 32), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldatasize(), add(array_allocation_size_array_address_dyn(var_count), /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                /// @src 62:41071:41100  "vaults = new address[](count)"
                var_vaults_mpos := memPtr
                /// @src 62:41110:41124  "uint256 cursor"
                let var_cursor := /** @src -1:-1:-1 */ 0
                /// @src 62:41110:41124  "uint256 cursor"
                var_cursor := /** @src -1:-1:-1 */ 0
                /// @src 62:41139:41148  "uint256 i"
                let var_i_1 := /** @src -1:-1:-1 */ 0
                /// @src 62:41139:41148  "uint256 i"
                var_i_1 := /** @src -1:-1:-1 */ 0
                /// @src 62:41134:41284  "for (uint256 i; i < policy.assets.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:41139:41148  "uint256 i"
                {
                    /// @src 62:41176:41179  "++i"
                    var_i_1 := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:41176:41179  "++i" */ var_i_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:41176:41179  "++i"
                {
                    /// @src 62:41154:41167  "policy.assets"
                    let _3 := add(var_policy_65157_offset, /** @src 62:40966:40979  "policy.assets" */ 32)
                    /// @src 62:41154:41167  "policy.assets"
                    let expr_65208_offset, expr_65208_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65157_offset, _3)
                    /// @src 62:41150:41174  "i < policy.assets.length"
                    if iszero(lt(var_i_1, /** @src 62:41154:41174  "policy.assets.length" */ expr_65208_length))
                    /// @src 62:41150:41174  "i < policy.assets.length"
                    { break }
                    /// @src 62:41199:41212  "policy.assets"
                    let expr_65215_offset, expr_65215_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65157_offset, _3)
                    /// @src 62:41199:41221  "policy.assets[i].token"
                    let expr_1 := read_from_calldatat_address(/** @src 62:41199:41215  "policy.assets[i]" */ calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_65215_offset, expr_65215_length, var_i_1))
                    /// @src 62:41195:41273  "if (policy.assets[i].token != asset) vaults[cursor++] = policy.assets[i].token"
                    if /** @src 62:41199:41230  "policy.assets[i].token != asset" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:41199:41230  "policy.assets[i].token != asset" */ expr_1, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:41199:41230  "policy.assets[i].token != asset" */ var_asset, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                    /// @src 62:41195:41273  "if (policy.assets[i].token != asset) vaults[cursor++] = policy.assets[i].token"
                    {
                        /// @src 62:41251:41264  "policy.assets"
                        let expr_65226_offset, expr_65226_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65157_offset, _3)
                        /// @src 62:41251:41273  "policy.assets[i].token"
                        let expr_2 := read_from_calldatat_address(/** @src 62:41251:41267  "policy.assets[i]" */ calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_65226_offset, expr_65226_length, var_i_1))
                        /// @src 62:41239:41247  "cursor++"
                        let _4 := var_cursor
                        var_cursor := increment_uint256(var_cursor)
                        /// @src 62:41232:41273  "vaults[cursor++] = policy.assets[i].token"
                        let _5 := memory_array_index_access_address_dyn(memPtr, _4)
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        mstore(_5, and(expr_2, sub(shl(160, 1), 1)))
                    }
                }
            }
            /// @ast-id 65097 @src 62:40029:40287  "function _hasToken(IntentTypesV2.Policy calldata policy, address token) private pure returns (bool) {..."
            function fun_hasToken(var_policy_65064_offset, var_token) -> var
            {
                /// @src 62:40144:40153  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:40144:40153  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:40139:40259  "for (uint256 i; i < policy.assets.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:40144:40153  "uint256 i"
                {
                    /// @src 62:40181:40184  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:40181:40184  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:40181:40184  "++i"
                {
                    /// @src 62:40159:40172  "policy.assets"
                    let _1 := add(var_policy_65064_offset, 32)
                    let expr_65076_offset, expr_65076_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65064_offset, _1)
                    /// @src 62:40155:40179  "i < policy.assets.length"
                    if iszero(lt(var_i, /** @src 62:40159:40179  "policy.assets.length" */ expr_65076_length))
                    /// @src 62:40155:40179  "i < policy.assets.length"
                    { break }
                    /// @src 62:40204:40217  "policy.assets"
                    let expr_65083_offset, expr_65083_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_65064_offset, _1)
                    /// @src 62:40204:40226  "policy.assets[i].token"
                    let expr := read_from_calldatat_address(/** @src 62:40204:40220  "policy.assets[i]" */ calldata_array_index_access_struct_AssetConstraint_calldata_dyn_calldata(expr_65083_offset, expr_65083_length, var_i))
                    /// @src 62:40200:40248  "if (policy.assets[i].token == token) return true"
                    if /** @src 62:40204:40235  "policy.assets[i].token == token" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:40204:40235  "policy.assets[i].token == token" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:40204:40235  "policy.assets[i].token == token" */ var_token, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:40200:40248  "if (policy.assets[i].token == token) return true"
                    {
                        /// @src 62:40237:40248  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:40237:40248  "return true"
                        leave
                    }
                }
                /// @src 62:40268:40280  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            /// @ast-id 65284 @src 62:41296:41594  "function _hasDuplicate(address[] memory values) private pure returns (bool) {..."
            function fun_hasDuplicate(var_values_65239_mpos) -> var
            {
                /// @src 62:41387:41396  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:41387:41396  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:41382:41566  "for (uint256 i; i < values.length; ++i) {..."
                for { }
                /** @src 62:41457:41458  "1" */ 0x01
                /// @src 62:41387:41396  "uint256 i"
                {
                    /// @src 62:41417:41420  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:41417:41420  "++i" */ var_i, /** @src 62:41457:41458  "1" */ 0x01)
                }
                /// @src 62:41417:41420  "++i"
                {
                    /// @src 62:41398:41415  "i < values.length"
                    if iszero(lt(var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:41402:41415  "values.length" */ var_values_65239_mpos)))
                    /// @src 62:41398:41415  "i < values.length"
                    { break }
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    let sum := add(var_i, /** @src 62:41457:41458  "1" */ 0x01)
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    if gt(var_i, sum)
                    {
                        /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                        mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, shl(224, 0x4e487b71))
                        /// @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))"
                        mstore(4, 0x11)
                        revert(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0, /** @src 62:1052:1123  "bytes4(keccak256(\"buyERC721(address,uint256,address,uint256,address)\"))" */ 0x24)
                    }
                    /// @src 62:41441:41458  "uint256 j = i + 1"
                    let var_j := sum
                    /// @src 62:41436:41556  "for (uint256 j = i + 1; j < values.length; ++j) {..."
                    for { }
                    /** @src 62:41457:41458  "1" */ 0x01
                    /// @src 62:41441:41458  "uint256 j = i + 1"
                    {
                        /// @src 62:41479:41482  "++j"
                        var_j := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:41479:41482  "++j" */ var_j, /** @src 62:41457:41458  "1" */ 0x01)
                    }
                    /// @src 62:41479:41482  "++j"
                    {
                        /// @src 62:41460:41477  "j < values.length"
                        if iszero(lt(var_j, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:41464:41477  "values.length" */ var_values_65239_mpos)))
                        /// @src 62:41460:41477  "j < values.length"
                        { break }
                        /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                        let cleaned := and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(/** @src 62:41506:41515  "values[i]" */ memory_array_index_access_address_dyn(var_values_65239_mpos, var_i)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                        /// @src 62:41502:41541  "if (values[i] == values[j]) return true"
                        if /** @src 62:41506:41528  "values[i] == values[j]" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ cleaned, and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(/** @src 62:41519:41528  "values[j]" */ memory_array_index_access_address_dyn(var_values_65239_mpos, var_j)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                        /// @src 62:41502:41541  "if (values[i] == values[j]) return true"
                        {
                            /// @src 62:41530:41541  "return true"
                            var := /** @src 62:41457:41458  "1" */ 0x01
                            /// @src 62:41530:41541  "return true"
                            leave
                        }
                    }
                }
                /// @src 62:41575:41587  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            /// @ast-id 65154 @src 62:40293:40757  "function _hasAllowance(IntentTypesV2.Policy calldata policy, address token, address spender, uint256 maximum)..."
            function fun_hasAllowance_31680(var_policy_offset, var_token, var_spender) -> var
            {
                /// @src 62:40474:40483  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:40474:40483  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:40469:40729  "for (uint256 i; i < policy.allowances.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:40474:40483  "uint256 i"
                {
                    /// @src 62:40515:40518  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:40515:40518  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:40515:40518  "++i"
                {
                    /// @src 62:40489:40506  "policy.allowances"
                    let _1 := add(var_policy_offset, 64)
                    let expr_offset, expr_length := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:40485:40513  "i < policy.allowances.length"
                    if iszero(lt(var_i, /** @src 62:40489:40513  "policy.allowances.length" */ expr_length))
                    /// @src 62:40485:40513  "i < policy.allowances.length"
                    { break }
                    /// @src 62:40584:40601  "policy.allowances"
                    let expr_offset_1, expr_length_1 := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(var_policy_offset, _1)
                    /// @src 62:40584:40604  "policy.allowances[i]"
                    let expr_offset_2 := calldata_array_index_access_struct_AllowanceConstraint_calldata_dyn_calldata(expr_offset_1, expr_length_1, var_i)
                    /// @src 62:40622:40632  "item.token"
                    let expr := read_from_calldatat_address(expr_offset_2)
                    /// @src 62:40622:40668  "item.token == token && item.spender == spender"
                    let expr_1 := /** @src 62:40622:40641  "item.token == token" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:40622:40641  "item.token == token" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:40622:40641  "item.token == token" */ var_token, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:40622:40668  "item.token == token && item.spender == spender"
                    if expr_1
                    {
                        /// @src 62:40645:40657  "item.spender"
                        let expr_2 := read_from_calldatat_address(add(expr_offset_2, 32))
                        /// @src 62:40622:40668  "item.token == token && item.spender == spender"
                        expr_1 := /** @src 62:40645:40668  "item.spender == spender" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:40645:40668  "item.spender == spender" */ expr_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:40645:40668  "item.spender == spender" */ var_spender, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    }
                    /// @src 62:40622:40705  "item.token == token && item.spender == spender && item.maxFinalAllowance <= maximum"
                    let expr_3 := expr_1
                    if expr_1
                    {
                        expr_3 := /** @src 62:40672:40705  "item.maxFinalAllowance <= maximum" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:40672:40694  "item.maxFinalAllowance" */ add(expr_offset_2, /** @src 62:40489:40506  "policy.allowances" */ 64)))
                    }
                    /// @src 62:40618:40718  "if (item.token == token && item.spender == spender && item.maxFinalAllowance <= maximum) return true"
                    if expr_3
                    {
                        /// @src 62:40707:40718  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:40707:40718  "return true"
                        leave
                    }
                }
                /// @src 62:40738:40750  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            /// @ast-id 65154 @src 62:40293:40757  "function _hasAllowance(IntentTypesV2.Policy calldata policy, address token, address spender, uint256 maximum)..."
            function fun_hasAllowance(var_policy_65100_offset, var_token, var_spender, var_maximum) -> var
            {
                /// @src 62:40474:40483  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:40474:40483  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:40469:40729  "for (uint256 i; i < policy.allowances.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:40474:40483  "uint256 i"
                {
                    /// @src 62:40515:40518  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:40515:40518  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:40515:40518  "++i"
                {
                    /// @src 62:40489:40506  "policy.allowances"
                    let _1 := add(var_policy_65100_offset, 64)
                    let expr_65116_offset, expr_65116_length := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(var_policy_65100_offset, _1)
                    /// @src 62:40485:40513  "i < policy.allowances.length"
                    if iszero(lt(var_i, /** @src 62:40489:40513  "policy.allowances.length" */ expr_65116_length))
                    /// @src 62:40485:40513  "i < policy.allowances.length"
                    { break }
                    /// @src 62:40584:40601  "policy.allowances"
                    let expr_65128_offset, expr_65128_length := access_calldata_tail_array_struct_AllowanceConstraint_calldata_dyn_calldata(var_policy_65100_offset, _1)
                    /// @src 62:40584:40604  "policy.allowances[i]"
                    let expr_65130_offset := calldata_array_index_access_struct_AllowanceConstraint_calldata_dyn_calldata(expr_65128_offset, expr_65128_length, var_i)
                    /// @src 62:40622:40632  "item.token"
                    let expr := read_from_calldatat_address(expr_65130_offset)
                    /// @src 62:40622:40668  "item.token == token && item.spender == spender"
                    let expr_1 := /** @src 62:40622:40641  "item.token == token" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:40622:40641  "item.token == token" */ expr, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:40622:40641  "item.token == token" */ var_token, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:40622:40668  "item.token == token && item.spender == spender"
                    if expr_1
                    {
                        /// @src 62:40645:40657  "item.spender"
                        let expr_2 := read_from_calldatat_address(add(expr_65130_offset, 32))
                        /// @src 62:40622:40668  "item.token == token && item.spender == spender"
                        expr_1 := /** @src 62:40645:40668  "item.spender == spender" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:40645:40668  "item.spender == spender" */ expr_2, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:40645:40668  "item.spender == spender" */ var_spender, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    }
                    /// @src 62:40622:40705  "item.token == token && item.spender == spender && item.maxFinalAllowance <= maximum"
                    let expr_3 := expr_1
                    if expr_1
                    {
                        expr_3 := /** @src 62:40672:40705  "item.maxFinalAllowance <= maximum" */ iszero(gt(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ calldataload(/** @src 62:40672:40694  "item.maxFinalAllowance" */ add(expr_65130_offset, /** @src 62:40489:40506  "policy.allowances" */ 64)), /** @src 62:40672:40705  "item.maxFinalAllowance <= maximum" */ var_maximum))
                    }
                    /// @src 62:40618:40718  "if (item.token == token && item.spender == spender && item.maxFinalAllowance <= maximum) return true"
                    if expr_3
                    {
                        /// @src 62:40707:40718  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:40707:40718  "return true"
                        leave
                    }
                }
                /// @src 62:40738:40750  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
            /// @ast-id 64997 @src 62:38014:39443  "function _hasSwapShapeAssets(IntentTypesV2.Policy calldata policy, address input, address output, address recipient)..."
            function fun_hasSwapShapeAssets(var_policy_64951_offset, var_input, var_output, var_recipient) -> var_found
            {
                /// @src 62:38177:38187  "bool found"
                var_found := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:38313:38326  "policy.assets"
                let _1 := add(var_policy_64951_offset, 32)
                let expr_64963_offset, expr_64963_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_64951_offset, _1)
                /// @src 62:38309:38457  "if (policy.assets.length > 8) {..."
                if /** @src 62:38313:38337  "policy.assets.length > 8" */ gt(expr_64963_length, /** @src 62:38336:38337  "8" */ 0x08)
                /// @src 62:38309:38457  "if (policy.assets.length > 8) {..."
                {
                    /// @src 62:38360:38446  "_hasToken(policy, input) && _hasAsset(policy, output, type(uint256).max, recipient, 0)"
                    let expr := /** @src 62:38360:38384  "_hasToken(policy, input)" */ fun_hasToken(var_policy_64951_offset, var_input)
                    /// @src 62:38360:38446  "_hasToken(policy, input) && _hasAsset(policy, output, type(uint256).max, recipient, 0)"
                    if expr
                    {
                        expr := /** @src 62:38388:38446  "_hasAsset(policy, output, type(uint256).max, recipient, 0)" */ fun_hasAsset(var_policy_64951_offset, var_output, var_recipient)
                    }
                    /// @src 62:38353:38446  "return _hasToken(policy, input) && _hasAsset(policy, output, type(uint256).max, recipient, 0)"
                    var_found := expr
                    leave
                }
                /// @src 62:38516:38529  "policy.assets"
                let expr_64993_offset, expr_64993_length := access_calldata_tail_array_struct_AssetConstraint_calldata_dyn_calldata(var_policy_64951_offset, _1)
                /// @src 62:38539:39437  "assembly (\"memory-safe\") {..."
                let var_input_1 := and(var_input, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                /// @src 62:38539:39437  "assembly (\"memory-safe\") {..."
                let var_output_1 := and(var_output, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                /// @src 62:38539:39437  "assembly (\"memory-safe\") {..."
                let var_recipient_1 := and(var_recipient, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                /// @src 62:38539:39437  "assembly (\"memory-safe\") {..."
                let usr$end := add(expr_64993_offset, mul(expr_64993_length, 0xa0))
                let usr$witnesses := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:38539:39437  "assembly (\"memory-safe\") {..."
                let usr$cursor := expr_64993_offset
                for { }
                lt(usr$cursor, usr$end)
                {
                    usr$cursor := add(usr$cursor, 0xa0)
                }
                {
                    let usr$token := and(calldataload(usr$cursor), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                    /// @src 62:38539:39437  "assembly (\"memory-safe\") {..."
                    if eq(usr$token, var_input_1)
                    {
                        usr$witnesses := or(usr$witnesses, 1)
                    }
                    if eq(usr$token, var_output_1)
                    {
                        if eq(and(calldataload(add(usr$cursor, 0x40)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), /** @src 62:38539:39437  "assembly (\"memory-safe\") {..." */ var_recipient_1)
                        {
                            usr$witnesses := or(usr$witnesses, 2)
                        }
                    }
                    if eq(usr$witnesses, 3)
                    {
                        var_found := 1
                        break
                    }
                }
            }
            /// @ast-id 64495 @src 62:32201:33526  "function _validateNftArguments(..."
            function fun_validateNftArguments(var_actualCollection, var_actualId, var_payToken, var_price, var_receiver, var_collection, var_tokenId, var_tokenCommitment, var_paymentToken, var_maxPayment, var_recipient, var_requireExactToken)
            {
                /// @src 62:32603:32633  "actualCollection != collection"
                let _1 := eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:32603:32633  "actualCollection != collection" */ var_actualCollection, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:32603:32633  "actualCollection != collection" */ var_collection, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                /// @src 62:32603:32661  "actualCollection != collection || payToken != paymentToken"
                let expr := /** @src 62:32603:32633  "actualCollection != collection" */ iszero(_1)
                /// @src 62:32603:32661  "actualCollection != collection || payToken != paymentToken"
                if _1
                {
                    expr := /** @src 62:32637:32661  "payToken != paymentToken" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:32637:32661  "payToken != paymentToken" */ var_payToken, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:32637:32661  "payToken != paymentToken" */ var_paymentToken, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                }
                /// @src 62:32599:32830  "if (actualCollection != collection || payToken != paymentToken) {..."
                if expr
                {
                    /// @src 62:32766:32804  "abi.encode(actualCollection, payToken)"
                    let expr_64417_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:32766:32804  "abi.encode(actualCollection, payToken)"
                    let _2 := add(expr_64417_mpos, 0x20)
                    let _3 := sub(abi_encode_address_address(_2, var_actualCollection, var_payToken), expr_64417_mpos)
                    mstore(expr_64417_mpos, add(_3, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                    /// @src 62:32766:32804  "abi.encode(actualCollection, payToken)"
                    finalize_allocation(expr_64417_mpos, _3)
                    /// @src 62:32756:32805  "keccak256(abi.encode(actualCollection, payToken))"
                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _2, mload(/** @src 62:32756:32805  "keccak256(abi.encode(actualCollection, payToken))" */ expr_64417_mpos)))
                }
                /// @src 62:32857:32897  "requireExactToken && actualId != tokenId"
                let expr_1 := var_requireExactToken
                if var_requireExactToken
                {
                    expr_1 := /** @src 62:32878:32897  "actualId != tokenId" */ iszero(eq(var_actualId, var_tokenId))
                }
                /// @src 62:32856:32992  "(requireExactToken && actualId != tokenId)..."
                let expr_2 := expr_1
                if iszero(expr_1)
                {
                    /// @src 62:32919:32991  "!requireExactToken && keccak256(abi.encode(actualId)) != tokenCommitment"
                    let expr_3 := /** @src 62:32919:32937  "!requireExactToken" */ iszero(var_requireExactToken)
                    /// @src 62:32919:32991  "!requireExactToken && keccak256(abi.encode(actualId)) != tokenCommitment"
                    if expr_3
                    {
                        /// @src 62:32951:32971  "abi.encode(actualId)"
                        let expr_64435_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                        /// @src 62:32951:32971  "abi.encode(actualId)"
                        let _4 := add(expr_64435_mpos, 0x20)
                        /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                        mstore(_4, var_actualId)
                        /// @src 62:32951:32971  "abi.encode(actualId)"
                        mstore(expr_64435_mpos, 0x20)
                        finalize_allocation(expr_64435_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                        /// @src 62:32919:32991  "!requireExactToken && keccak256(abi.encode(actualId)) != tokenCommitment"
                        expr_3 := /** @src 62:32941:32991  "keccak256(abi.encode(actualId)) != tokenCommitment" */ iszero(eq(/** @src 62:32941:32972  "keccak256(abi.encode(actualId))" */ keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _4, mload(/** @src 62:32941:32972  "keccak256(abi.encode(actualId))" */ expr_64435_mpos)), /** @src 62:32941:32991  "keccak256(abi.encode(actualId)) != tokenCommitment" */ var_tokenCommitment))
                    }
                    /// @src 62:32856:32992  "(requireExactToken && actualId != tokenId)..."
                    expr_2 := expr_3
                }
                /// @src 62:32839:33194  "if (..."
                if expr_2
                {
                    /// @src 62:33122:33168  "abi.encode(actualId, tokenId, tokenCommitment)"
                    let expr_64452_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:33122:33168  "abi.encode(actualId, tokenId, tokenCommitment)"
                    let _5 := add(expr_64452_mpos, 0x20)
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(_5, var_actualId)
                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:33122:33168  "abi.encode(actualId, tokenId, tokenCommitment)" */ expr_64452_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_tokenId)
                    mstore(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:33122:33168  "abi.encode(actualId, tokenId, tokenCommitment)" */ expr_64452_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_tokenCommitment)
                    /// @src 62:33122:33168  "abi.encode(actualId, tokenId, tokenCommitment)"
                    mstore(expr_64452_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 96)
                    /// @src 62:33122:33168  "abi.encode(actualId, tokenId, tokenCommitment)"
                    finalize_allocation(expr_64452_mpos, 128)
                    /// @src 62:33112:33169  "keccak256(abi.encode(actualId, tokenId, tokenCommitment))"
                    fun_violate(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _5, mload(/** @src 62:33112:33169  "keccak256(abi.encode(actualId, tokenId, tokenCommitment))" */ expr_64452_mpos)))
                }
                /// @src 62:33203:33356  "if (price > maxPayment) {..."
                if /** @src 62:33207:33225  "price > maxPayment" */ gt(var_price, var_maxPayment)
                /// @src 62:33203:33356  "if (price > maxPayment) {..."
                {
                    /// @src 62:33314:33343  "abi.encode(price, maxPayment)"
                    let expr_64470_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:33314:33343  "abi.encode(price, maxPayment)"
                    let _6 := add(expr_64470_mpos, 0x20)
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(_6, var_price)
                    mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:33314:33343  "abi.encode(price, maxPayment)" */ expr_64470_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ var_maxPayment)
                    /// @src 62:33314:33343  "abi.encode(price, maxPayment)"
                    mstore(expr_64470_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                    /// @src 62:33314:33343  "abi.encode(price, maxPayment)"
                    finalize_allocation(expr_64470_mpos, 96)
                    /// @src 62:33304:33344  "keccak256(abi.encode(price, maxPayment))"
                    fun_violate_31665(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _6, mload(/** @src 62:33304:33344  "keccak256(abi.encode(price, maxPayment))" */ expr_64470_mpos)))
                }
                /// @src 62:33365:33520  "if (receiver != recipient) {..."
                if /** @src 62:33369:33390  "receiver != recipient" */ iszero(eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:33369:33390  "receiver != recipient" */ var_receiver, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)), and(/** @src 62:33369:33390  "receiver != recipient" */ var_recipient, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))))
                /// @src 62:33365:33520  "if (receiver != recipient) {..."
                {
                    /// @src 62:33476:33507  "abi.encode(receiver, recipient)"
                    let expr_64488_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:33476:33507  "abi.encode(receiver, recipient)"
                    let _7 := add(expr_64488_mpos, 0x20)
                    let _8 := sub(abi_encode_address_address(_7, var_receiver, var_recipient), expr_64488_mpos)
                    mstore(expr_64488_mpos, add(_8, /** @src 62:36602:36637  "abi.encode(value, minimum, maximum)" */ not(31)))
                    /// @src 62:33476:33507  "abi.encode(receiver, recipient)"
                    finalize_allocation(expr_64488_mpos, _8)
                    /// @src 62:33466:33508  "keccak256(abi.encode(receiver, recipient))"
                    fun_violate_31677(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _7, mload(/** @src 62:33466:33508  "keccak256(abi.encode(receiver, recipient))" */ expr_64488_mpos)))
                }
            }
            /// @ast-id 64535 @src 62:33532:33917  "function _validatePaymentValue(uint256 callValue, address paymentToken, uint256 price) private pure {..."
            function fun_validatePaymentValue(var_callValue, var_paymentToken, var_price)
            {
                /// @src 62:33666:33704  "paymentToken == address(0) ? price : 0"
                let expr := /** @src 62:33690:33691  "0" */ 0x00
                /// @src 62:33666:33704  "paymentToken == address(0) ? price : 0"
                switch /** @src 62:33666:33692  "paymentToken == address(0)" */ iszero(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ and(/** @src 62:33666:33692  "paymentToken == address(0)" */ var_paymentToken, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                case /** @src 62:33666:33704  "paymentToken == address(0) ? price : 0" */ 0 {
                    expr := /** @src 62:33690:33691  "0" */ 0x00
                }
                default /// @src 62:33666:33704  "paymentToken == address(0) ? price : 0"
                { expr := var_price }
                /// @src 62:33714:33911  "if (callValue != requiredValue) {..."
                if /** @src 62:33718:33744  "callValue != requiredValue" */ iszero(eq(var_callValue, expr))
                /// @src 62:33714:33911  "if (callValue != requiredValue) {..."
                {
                    /// @src 62:33849:33885  "abi.encode(callValue, requiredValue)"
                    let expr_64528_mpos := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(64)
                    /// @src 62:33849:33885  "abi.encode(callValue, requiredValue)"
                    let _1 := add(expr_64528_mpos, 0x20)
                    /// @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))"
                    mstore(_1, var_callValue)
                    mstore(/** @src 62:1181:1261  "bytes4(keccak256(\"buyERC1155(address,uint256,uint256,address,uint256,address)\"))" */ add(/** @src 62:33849:33885  "abi.encode(callValue, requiredValue)" */ expr_64528_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64), /** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ expr)
                    /// @src 62:33849:33885  "abi.encode(callValue, requiredValue)"
                    mstore(expr_64528_mpos, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 64)
                    /// @src 62:33849:33885  "abi.encode(callValue, requiredValue)"
                    finalize_allocation(expr_64528_mpos, 96)
                    /// @src 62:33839:33886  "keccak256(abi.encode(callValue, requiredValue))"
                    fun_violate_31678(keccak256(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ _1, mload(/** @src 62:33839:33886  "keccak256(abi.encode(callValue, requiredValue))" */ expr_64528_mpos)))
                }
            }
            /// @ast-id 65317 @src 62:41600:41825  "function _contains(address[] memory values, address value) private pure returns (bool) {..."
            function fun_contains(var_values_mpos, var_value) -> var
            {
                /// @src 62:41702:41711  "uint256 i"
                let var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:41702:41711  "uint256 i"
                var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
                /// @src 62:41697:41797  "for (uint256 i; i < values.length; ++i) {..."
                for { }
                /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                /// @src 62:41702:41711  "uint256 i"
                {
                    /// @src 62:41732:41735  "++i"
                    var_i := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ add(/** @src 62:41732:41735  "++i" */ var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1)
                }
                /// @src 62:41732:41735  "++i"
                {
                    /// @src 62:41713:41730  "i < values.length"
                    if iszero(lt(var_i, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ mload(/** @src 62:41717:41730  "values.length" */ var_values_mpos)))
                    /// @src 62:41713:41730  "i < values.length"
                    { break }
                    /// @src 62:626:42167  "contract ScopeV11PolicyValidator {..."
                    let cleaned := and(/** @src 62:1608:1655  "bytes4(keccak256(\"grantRole(bytes32,address)\"))" */ mload(/** @src 62:41755:41764  "values[i]" */ memory_array_index_access_address_dyn(var_values_mpos, var_i)), /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1))
                    /// @src 62:41751:41786  "if (values[i] == value) return true"
                    if /** @src 62:41755:41773  "values[i] == value" */ eq(/** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ cleaned, and(/** @src 62:41755:41773  "values[i] == value" */ var_value, /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ sub(shl(160, 1), 1)))
                    /// @src 62:41751:41786  "if (values[i] == value) return true"
                    {
                        /// @src 62:41775:41786  "return true"
                        var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 1
                        /// @src 62:41775:41786  "return true"
                        leave
                    }
                }
                /// @src 62:41806:41818  "return false"
                var := /** @src 62:626:42167  "contract ScopeV11PolicyValidator {..." */ 0
            }
        }
        data ".metadata" hex"a2646970667358221220be5b32b2d6e10e8e134cb1ea85374b1774cce6db66ec1bf2353397b16b292ced64736f6c634300081a0033"
    }
}

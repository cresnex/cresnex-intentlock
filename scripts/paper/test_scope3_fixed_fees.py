"""Synthetic numeric checks for the independent fee reader, no RPC."""
import copy
import unittest
from scope3_comparative import validate_eip1559_evidence


class FixedFeeReaderTests(unittest.TestCase):
    def fixture(self):
        c = {'type': 'eip1559', 'maxFeePerGas': '2000000000', 'maxPriorityFeePerGas': '2000000000',
             'gas': '8000000', 'chainId': 31337, 'accessList': []}
        tx = {'nonce': 0, 'to': 'target', 'data': '0x1234', 'from': 'agent'}
        fields = {**c, 'nonce': 0, 'to': 'target', 'data': '0x1234', 'value': '0'}
        row = {'raw': {'transaction': tx, 'receipt': {'transactionHash': 'hash', 'effectiveGasPrice': '2000000000', 'type': 'eip1559'}},
               'pre_environment': {'hash': 'parent'}, 'post_environment': {'hash': 'block', 'number': 19, 'baseFeePerGas': '100000000'},
               'fee_evidence': {'configuration': c, 'signed': {'fields': fields, 'serialized': '0x02SYNTHETIC_NOT_RLP', 'transaction_hash': 'hash'},
                                'signer': 'agent', 'parent_hash': 'parent', 'pending_number': '19', 'pending_base_fee_wei': '100000000',
                                'observed': {'mined_fields': fields, 'transaction_hash': 'hash', 'mined_from': 'agent', 'block': {'parentHash': 'parent', 'hash': 'block', 'number': '19', 'baseFeePerGas': '100000000'},
                                             'effective_gas_price_wei': '2000000000', 'realized_priority_fee_wei': '1900000000', 'receipt_type': 'eip1559'}}}
        return {'selected_transaction_fees': c}, row

    def test_positive(self):
        self.assertTrue(validate_eip1559_evidence(*self.fixture()))

    def test_numeric_type_and_identity_corruption_rejected(self):
        changes = [lambda r: r['fee_evidence']['observed']['mined_fields'].update(maxFeePerGas='1'),
                   lambda r: r['fee_evidence']['observed']['mined_fields'].update(maxPriorityFeePerGas='1'),
                   lambda r: r['fee_evidence']['observed'].update(realized_priority_fee_wei='0'),
                   lambda r: r['fee_evidence']['observed']['block'].update(baseFeePerGas='3000000000'),
                   lambda r: r['raw']['receipt'].update(type='legacy'),
                   lambda r: r['raw']['receipt'].update(effectiveGasPrice='1'),
                   lambda r: r['fee_evidence']['signed'].update(serialized='0xf8'),
                   lambda r: r['fee_evidence'].update(signer='owner')]
        for change in changes:
            request, row = self.fixture()
            row = copy.deepcopy(row)
            change(row)
            with self.assertRaises(ValueError):
                validate_eip1559_evidence(request, row)

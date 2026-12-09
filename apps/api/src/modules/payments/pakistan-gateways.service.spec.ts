import { describe, it, expect } from 'vitest';
import {
  CodRiskEngine,
  EasyPaisaGateway,
  JazzCashGateway,
  RaastReferenceGenerator,
} from './pakistan-gateways.service';

describe('PakistanGatewaysService', () => {
  it('signs and verifies JazzCash callbacks with timing-safe HMAC', () => {
    const jc = new JazzCashGateway({
      merchantId: 'MC12345',
      password: 'secret',
      integritySalt: 'test-salt-999',
    });
    const payload = jc.buildPayload(150_000, 'ORD1001', 'https://voltbook.pk/cb');
    expect(payload.pp_Amount).toBe('15000000');
    expect(jc.verifyCallback(payload as unknown as Record<string, unknown>).valid).toBe(true);

    const tampered = { ...payload, pp_Amount: '100' };
    expect(jc.verifyCallback(tampered as unknown as Record<string, unknown>).valid).toBe(false);
  });

  it('signs and verifies EasyPaisa HMAC payloads', () => {
    const ep = new EasyPaisaGateway({
      storeId: 'ST001',
      hashKey: '1234567890abcdef',
      accountNum: '03001234567',
    });
    const payload = ep.buildPayload(189_900, 'ORD1002', 'https://voltbook.pk/ep-cb');
    expect(ep.verifyCallback(payload).valid).toBe(true);
  });

  it('generates valid Raast transfer references', () => {
    const raast = new RaastReferenceGenerator();
    const ref = raast.generate('VB-90210', 275_000);
    expect(raast.isValidReference(ref.reference)).toBe(true);
  });

  it('enforces FBR PKR 200k COD cash cap and 10% advance deposit', () => {
    const cod = new CodRiskEngine();
    const high = cod.assess({
      orderTotalPkr: 350_000,
      isFirstTimeCod: true,
      priorCancellations: 0,
      priorDeliveredOrders: 0,
    });
    expect(high.cashCapBreached).toBe(true);
    expect(high.requiresDeposit).toBe(true);
    expect(high.depositAmountPkr).toBeGreaterThanOrEqual(150_000);
  });
});

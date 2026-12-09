/**
 * Pakistan Payment Gateways — JazzCash, EasyPaisa, Raast/Bank Transfer, COD.
 * Co-authored by DeepSeek (core gateways, timing-safe verifiers, FBR COD Risk Engine)
 * and Gemini (JazzCash v1.1 hashMode switch + EasyPaisa AES-128-ECB option).
 *
 * Zero external dependencies (Node `crypto` only). Stateless, concurrency-safe.
 */

import { createCipheriv, createHmac, randomBytes, timingSafeEqual } from 'node:crypto';

export type PaymentGateway = 'jazzcash' | 'easypaisa' | 'raast' | 'cod';

export interface JazzCashConfig {
  merchantId: string;
  password: string;
  integritySalt: string;
  /** 'values' (standard v1.1 salt&val1&val2) or 'keyValue' (salt + k=v&...) */
  hashMode?: 'values' | 'keyValue';
}

export interface EasyPaisaConfig {
  storeId: string;
  hashKey: string;
  accountNum: string;
  /** 'hmac' or 'aes-128-ecb' (confirm against EasyPaisa merchant onboarding pack) */
  signMode?: 'hmac' | 'aes-128-ecb';
}

export interface JazzCashPayload {
  pp_Version: string;
  pp_TxnType: string;
  pp_Language: string;
  pp_MerchantID: string;
  pp_Password: string;
  pp_TxnRefNo: string;
  pp_Amount: string;
  pp_TxnCurrency: string;
  pp_TxnDateTime: string;
  pp_BillReference: string;
  pp_Description: string;
  pp_ReturnURL: string;
  pp_SecureHash: string;
}

export interface EasyPaisaPayload {
  storeId: string;
  amount: string;
  orderRefNum: string;
  postBackURL: string;
  merchantHashedReq: string;
  [key: string]: string;
}

export interface CallbackVerification {
  valid: boolean;
  reason: string;
}

export interface CodOrderContext {
  orderTotalPkr: number;
  isFirstTimeCod: boolean;
  priorCancellations: number;
  priorDeliveredOrders: number;
}

export interface CodRiskAssessment {
  allowed: boolean;
  requiresDeposit: boolean;
  depositAmountPkr: number;
  depositPercentage: number;
  reasons: string[];
  cashCapBreached: boolean;
}

export interface RaastTransferReference {
  reference: string;
  orderId: string;
  amountPkr: number;
  iban: string;
  accountTitle: string;
  expiresAt: string;
}

export const FBR_COD_CASH_CAP_PKR = 200_000;
export const HIGH_VALUE_THRESHOLD_PKR = 250_000;
export const HIGH_VALUE_DEPOSIT_PCT = 0.1;

const toPaisa = (pkr: number): string => {
  if (!Number.isFinite(pkr) || pkr <= 0) {
    throw new Error('Amount must be positive finite PKR');
  }
  return Math.round(pkr * 100).toString();
};

const safeCompareHex = (a: string, b: string): boolean => {
  if (typeof a !== 'string' || typeof b !== 'string') return false;
  const bufA = Buffer.from(a.toLowerCase(), 'utf8');
  const bufB = Buffer.from(b.toLowerCase(), 'utf8');
  if (bufA.length !== bufB.length) {
    const dummy = Buffer.alloc(bufA.length);
    timingSafeEqual(bufA, dummy);
    return false;
  }
  return timingSafeEqual(bufA, bufB);
};

export class JazzCashGateway {
  private readonly hashMode: 'values' | 'keyValue';

  constructor(private readonly config: JazzCashConfig) {
    this.hashMode = config.hashMode ?? 'values';
  }

  buildPayload(
    amountPkr: number,
    txnRefNo: string,
    returnUrl: string,
    description = 'VoltBook Laptop Purchase',
  ): JazzCashPayload {
    const now = new Date();
    const dt = `${now.getUTCFullYear()}${String(now.getUTCMonth() + 1).padStart(2, '0')}${String(now.getUTCDate()).padStart(2, '0')}${String(now.getUTCHours()).padStart(2, '0')}${String(now.getUTCMinutes()).padStart(2, '0')}${String(now.getUTCSeconds()).padStart(2, '0')}`;

    const fields: Record<string, string> = {
      pp_Version: '1.1',
      pp_TxnType: 'MWALLET',
      pp_Language: 'EN',
      pp_MerchantID: this.config.merchantId,
      pp_Password: this.config.password,
      pp_TxnRefNo: txnRefNo,
      pp_Amount: toPaisa(amountPkr),
      pp_TxnCurrency: 'PKR',
      pp_TxnDateTime: dt,
      pp_BillReference: txnRefNo,
      pp_Description: description,
      pp_ReturnURL: returnUrl,
    };

    return {
      ...fields,
      pp_SecureHash: this.computeSecureHash(fields),
    } as JazzCashPayload;
  }

  verifyCallback(payload: Record<string, unknown>): CallbackVerification {
    const received = payload['pp_SecureHash'];
    if (typeof received !== 'string' || received.length === 0) {
      return { valid: false, reason: 'missing pp_SecureHash' };
    }

    const ppFields: Record<string, string> = {};
    for (const [key, value] of Object.entries(payload)) {
      if (key === 'pp_SecureHash' || !key.startsWith('pp_')) continue;
      if (value === null || value === undefined || value === '') continue;
      ppFields[key] = String(value);
    }

    const expected = this.computeSecureHash(ppFields);
    return safeCompareHex(expected, received)
      ? { valid: true, reason: 'signature verified' }
      : { valid: false, reason: 'pp_SecureHash mismatch' };
  }

  private computeSecureHash(fields: Record<string, string>): string {
    const sortedKeys = Object.keys(fields)
      .filter((k) => fields[k] !== '' && fields[k] !== undefined)
      .sort();

    const message =
      this.hashMode === 'values'
        ? `${this.config.integritySalt}&${sortedKeys.map((k) => fields[k]).join('&')}`
        : `${this.config.integritySalt}${sortedKeys.map((k) => `${k}=${fields[k]}`).join('&')}`;

    return createHmac('sha256', this.config.integritySalt)
      .update(message, 'utf8')
      .digest('hex')
      .toLowerCase();
  }
}

export class EasyPaisaGateway {
  private readonly signMode: 'hmac' | 'aes-128-ecb';

  constructor(private readonly config: EasyPaisaConfig) {
    this.signMode = config.signMode ?? 'hmac';
  }

  buildPayload(amountPkr: number, orderRefNum: string, postBackURL: string): EasyPaisaPayload {
    const fields: Record<string, string> = {
      storeId: this.config.storeId,
      amount: amountPkr.toFixed(2),
      orderRefNum,
      postBackURL,
    };

    const signable = Object.keys(fields)
      .sort()
      .map((k) => `${k}=${fields[k]}`)
      .join('&');

    return {
      storeId: fields.storeId,
      amount: fields.amount,
      orderRefNum: fields.orderRefNum,
      postBackURL: fields.postBackURL,
      merchantHashedReq: this.sign(signable),
    };
  }

  verifyCallback(payload: Record<string, unknown>): CallbackVerification {
    const received = payload['merchantHashedReq'] ?? payload['hash'];
    if (typeof received !== 'string' || received.length === 0) {
      return { valid: false, reason: 'missing merchantHashedReq/hash' };
    }

    const fields: Record<string, string> = {};
    for (const [key, value] of Object.entries(payload)) {
      if (key === 'merchantHashedReq' || key === 'hash') continue;
      if (value === null || value === undefined) continue;
      fields[key] = String(value);
    }

    const signable = Object.keys(fields)
      .sort()
      .map((k) => `${k}=${fields[k]}`)
      .join('&');

    const expected = this.sign(signable);
    return safeCompareHex(expected, received)
      ? { valid: true, reason: 'signature verified' }
      : { valid: false, reason: 'merchantHashedReq mismatch' };
  }

  private sign(signable: string): string {
    if (this.signMode === 'aes-128-ecb') {
      const keyBuf = Buffer.alloc(16);
      Buffer.from(this.config.hashKey, 'utf8').copy(keyBuf, 0, 0, 16);
      const cipher = createCipheriv('aes-128-ecb', keyBuf, null);
      return Buffer.concat([cipher.update(signable, 'utf8'), cipher.final()]).toString('base64');
    }
    return createHmac('sha256', this.config.hashKey)
      .update(signable, 'utf8')
      .digest('hex')
      .toLowerCase();
  }
}

export class RaastReferenceGenerator {
  constructor(
    private readonly iban = process.env.RAAST_IBAN ?? 'PK36MEZN0002810104567890',
    private readonly accountTitle = process.env.RAAST_ACCOUNT_TITLE ?? 'VoltBook Technologies Pvt Ltd',
  ) {}

  generate(orderId: string, amountPkr: number, ttlMinutes = 60): RaastTransferReference {
    if (!orderId || orderId.length < 3) throw new Error('orderId too short');
    if (!Number.isFinite(amountPkr) || amountPkr <= 0) throw new Error('invalid amount');

    const random = randomBytes(3).toString('hex').toUpperCase();
    const ts = Date.now().toString(36).toUpperCase();
    const cleanId = orderId.replace(/[^A-Za-z0-9]/g, '').toUpperCase().slice(0, 12);
    const reference = `LPT-${cleanId}-${random}-${ts}`;
    const expiresAt = new Date(Date.now() + ttlMinutes * 60_000).toISOString();

    return {
      reference,
      orderId,
      amountPkr,
      iban: this.iban,
      accountTitle: this.accountTitle,
      expiresAt,
    };
  }

  isValidReference(ref: string): boolean {
    return /^LPT-[A-Z0-9]{3,12}-[A-F0-9]{6}-[A-Z0-9]+$/.test(ref);
  }
}

export class CodRiskEngine {
  assess(ctx: CodOrderContext): CodRiskAssessment {
    const reasons: string[] = [];
    let requiresDeposit = false;
    let depositPercentage = 0;
    let allowed = true;

    const cashCapBreached = ctx.orderTotalPkr > FBR_COD_CASH_CAP_PKR;
    if (cashCapBreached) {
      allowed = false;
      requiresDeposit = true;
      depositPercentage = Math.max(
        HIGH_VALUE_DEPOSIT_PCT,
        (ctx.orderTotalPkr - FBR_COD_CASH_CAP_PKR) / ctx.orderTotalPkr,
      );
      reasons.push(
        `Exceeds FBR cash cap (PKR ${FBR_COD_CASH_CAP_PKR.toLocaleString()}) — digital advance required for excess`,
      );
    }

    if (ctx.orderTotalPkr > HIGH_VALUE_THRESHOLD_PKR) {
      requiresDeposit = true;
      depositPercentage = Math.max(depositPercentage, HIGH_VALUE_DEPOSIT_PCT);
      reasons.push(
        `High-value laptop (> PKR ${HIGH_VALUE_THRESHOLD_PKR.toLocaleString()}) requires 10% Raast/JazzCash advance`,
      );
    }

    if (ctx.priorCancellations >= 2) {
      requiresDeposit = true;
      depositPercentage = Math.max(depositPercentage, HIGH_VALUE_DEPOSIT_PCT);
      reasons.push(`Prior COD cancellations (${ctx.priorCancellations}) require advance deposit`);
    }

    if (ctx.priorDeliveredOrders >= 3 && ctx.priorCancellations === 0 && !cashCapBreached) {
      requiresDeposit = false;
      depositPercentage = 0;
      reasons.push('Trusted repeat customer with clean COD history');
    }

    if (reasons.length === 0) {
      reasons.push('Standard COD eligible — no risk flags');
    }

    return {
      allowed,
      requiresDeposit,
      depositAmountPkr: requiresDeposit ? Math.ceil(ctx.orderTotalPkr * depositPercentage) : 0,
      depositPercentage,
      reasons,
      cashCapBreached,
    };
  }
}

export class PakistanGatewaysService {
  readonly jazzcash: JazzCashGateway | null;
  readonly easypaisa: EasyPaisaGateway | null;
  readonly raast: RaastReferenceGenerator;
  readonly cod: CodRiskEngine;

  constructor(config: { jazzcash?: JazzCashConfig; easypaisa?: EasyPaisaConfig }) {
    this.jazzcash = config.jazzcash ? new JazzCashGateway(config.jazzcash) : null;
    this.easypaisa = config.easypaisa ? new EasyPaisaGateway(config.easypaisa) : null;
    this.raast = new RaastReferenceGenerator();
    this.cod = new CodRiskEngine();
  }
}

import { Router } from 'express';
import { z } from 'zod';
import { PakistanGatewaysService } from './pakistan-gateways.service';
import { prisma } from '../../config/prisma';
import { env } from '../../config/env';

export const pakistanPaymentsRouter = Router();

const pkService = new PakistanGatewaysService({
  jazzcash: process.env.JAZZCASH_MERCHANT_ID
    ? {
        merchantId: process.env.JAZZCASH_MERCHANT_ID,
        password: process.env.JAZZCASH_PASSWORD ?? '',
        integritySalt: process.env.JAZZCASH_INTEGRITY_SALT ?? '',
      }
    : undefined,
  easypaisa: process.env.EASYPAISA_STORE_ID
    ? {
        storeId: process.env.EASYPAISA_STORE_ID,
        hashKey: process.env.EASYPAISA_HASH_KEY ?? '',
        accountNum: process.env.EASYPAISA_ACCOUNT_NUM ?? '',
      }
    : undefined,
});

const InitPaymentSchema = z.object({
  orderId: z.string().min(3),
  amountPkr: z.number().positive(),
  description: z.string().max(120).optional(),
});

pakistanPaymentsRouter.post('/jazzcash/initiate', (req, res, next) => {
  try {
    if (!pkService.jazzcash) {
      res.status(503).json({ error: 'JazzCash credentials not configured in .env' });
      return;
    }
    const { orderId, amountPkr, description } = InitPaymentSchema.parse(req.body);
    const payload = pkService.jazzcash.buildPayload(
      amountPkr,
      orderId,
      `${env.frontendUrl}/api/payments/pk/jazzcash/callback`,
      description,
    );
    res.json({ data: payload });
  } catch (err) {
    next(err);
  }
});

pakistanPaymentsRouter.post('/jazzcash/callback', async (req, res, next) => {
  try {
    if (!pkService.jazzcash) {
      res.status(503).json({ error: 'JazzCash not configured' });
      return;
    }
    const check = pkService.jazzcash.verifyCallback(req.body as Record<string, unknown>);
    if (!check.valid) {
      res.status(400).json({ error: check.reason });
      return;
    }
    const txnRef = String((req.body as Record<string, unknown>)['pp_TxnRefNo'] ?? '');
    if (txnRef) {
      await prisma.order.updateMany({
        where: { id: txnRef, status: 'PLACED' },
        data: { status: 'PAID' },
      });
    }
    res.json({ received: true, verified: true });
  } catch (err) {
    next(err);
  }
});

pakistanPaymentsRouter.post('/easypaisa/initiate', (req, res, next) => {
  try {
    if (!pkService.easypaisa) {
      res.status(503).json({ error: 'EasyPaisa credentials not configured in .env' });
      return;
    }
    const { orderId, amountPkr } = InitPaymentSchema.parse(req.body);
    const payload = pkService.easypaisa.buildPayload(
      amountPkr,
      orderId,
      `${env.frontendUrl}/api/payments/pk/easypaisa/callback`,
    );
    res.json({ data: payload });
  } catch (err) {
    next(err);
  }
});

pakistanPaymentsRouter.post('/raast/reference', (req, res, next) => {
  try {
    const { orderId, amountPkr } = InitPaymentSchema.parse(req.body);
    const ref = pkService.raast.generate(orderId, amountPkr);
    res.status(201).json({ data: ref });
  } catch (err) {
    next(err);
  }
});

const CodAssessSchema = z.object({
  orderTotalPkr: z.number().positive(),
  isFirstTimeCod: z.boolean().default(true),
  priorCancellations: z.number().int().min(0).default(0),
  priorDeliveredOrders: z.number().int().min(0).default(0),
});

pakistanPaymentsRouter.post('/cod/assess', (req, res, next) => {
  try {
    const ctx = CodAssessSchema.parse(req.body);
    res.json({ data: pkService.cod.assess(ctx) });
  } catch (err) {
    next(err);
  }
});

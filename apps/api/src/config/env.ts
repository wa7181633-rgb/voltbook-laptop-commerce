import dotenv from 'dotenv';
dotenv.config();

export const env = {
  port: Number(process.env.PORT ?? 4000),
  nodeEnv: process.env.NODE_ENV ?? 'development',
  jwtSecret: process.env.JWT_SECRET ?? 'dev-only-insecure-secret-change-in-prod-32ch',
  corsOrigin: process.env.CORS_ORIGIN ?? 'http://localhost:5173',
};

import mongoose from 'mongoose';
import { resolveTier } from '../config/tierConfig.js';

const userSchema = new mongoose.Schema(
  {
    googleId: { type: String, unique: true, index: true },
    email: { type: String, index: true },
    name: String,
    photoUrl: String,
    subscriptionTier: { type: String, default: 'free' },
    usageCount: { type: Number, default: 0 },
    usageLimit: { type: Number, default: resolveTier('free').monthlyLimit },
    lastReset: { type: Date, default: () => new Date() },
  },
  { timestamps: true }
);

userSchema.methods.ensureReset = function ensureReset() {
  const now = new Date();
  const last = this.lastReset || new Date(0);
  const monthChanged =
    now.getMonth() !== last.getMonth() || now.getFullYear() !== last.getFullYear();
  if (monthChanged) {
    const tier = resolveTier(this.subscriptionTier);
    this.usageCount = 0;
    this.usageLimit = tier.monthlyLimit;
    this.lastReset = now;
  }
};

export const User = mongoose.model('User', userSchema);

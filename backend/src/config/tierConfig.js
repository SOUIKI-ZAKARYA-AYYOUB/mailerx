export const tierDefaults = {
  free: { monthlyLimit: 10, name: 'free' },
  standard: { monthlyLimit: 200, name: 'standard' },
  pro: { monthlyLimit: 1000, name: 'pro' },
};

export function resolveTier(tier) {
  return tierDefaults[tier] ?? tierDefaults.free;
}

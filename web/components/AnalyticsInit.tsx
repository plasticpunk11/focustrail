'use client';

import { useEffect } from 'react';
import { captureAttribution } from '@/lib/analytics';

export default function AnalyticsInit() {
  useEffect(() => {
    captureAttribution();
  }, []);
  return null;
}
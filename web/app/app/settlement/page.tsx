import type { Metadata } from 'next';
import SettlementView from '@/components/focus/SettlementView';

export const metadata: Metadata = {
  title: '结算',
  robots: { index: false, follow: false },
};

export default function AppSettlementPage() {
  return <SettlementView />;
}
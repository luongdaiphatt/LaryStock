import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'LaryStock · Quản lý tồn kho', description: 'Quản lý tồn kho và lợi nhuận Shopee' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="vi" suppressHydrationWarning><body>{children}</body></html>; }

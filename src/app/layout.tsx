import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'LaryStock \u00b7 Qu\u1ea3n l\u00fd t\u1ed3n kho', description: 'Qu\u1ea3n l\u00fd t\u1ed3n kho v\u00e0 l\u1ee3i nhu\u1eadn Shopee', icons: { icon: '/lary-corner-logo.jpg', shortcut: '/lary-corner-logo.jpg', apple: '/lary-corner-logo.jpg' } };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="vi" suppressHydrationWarning><body>{children}</body></html>; }

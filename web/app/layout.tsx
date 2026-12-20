import "./globals.css";
export const metadata = { title: "Res-Nova Web", description: "77 Concept DOI publications, section chart map, real mini-charts from extracted paper data." };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="en"><body>{children}</body></html>;
}

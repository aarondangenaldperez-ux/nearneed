import type { Metadata } from "next";
import "./globals.css";
export const metadata:Metadata={title:"Daymark — Your life, organized in one place",description:"A calmer way to keep track of your tasks, reminders, bills, subscriptions, and calendar.",applicationName:"Daymark",robots:{index:false,follow:false}};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="en"><body>{children}</body></html>}
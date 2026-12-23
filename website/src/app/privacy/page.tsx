import type { Metadata } from "next";
import { app } from "@/components/app-info";
import { LegalPage } from "@/components/legal-page";

export const metadata: Metadata = { title: "Privacy" };

export default function PrivacyPage() {
  return (
    <LegalPage title="Privacy" updated="23 December 2026">
      <p>
        Outgrow keeps what you write on your phone. The app doesn&rsquo;t collect anything, and we can&rsquo;t see your
        habits, your slips or your notes.
      </p>

      <h2>What the app stores</h2>
      <p>
        The habits you add, the days you log, any triggers and notes you write about a slip, and your settings. All of
        it is saved on your phone. The app doesn&rsquo;t have Android&rsquo;s internet permission, and it contains no
        ads, analytics or crash reporting.
      </p>

      <h2>When it can leave your phone</h2>
      <ul>
        <li>
          <strong>If you save a backup.</strong> You choose where the file goes. It isn&rsquo;t encrypted, so anyone who
          can open it can read it, including your notes.
        </li>
        <li>
          <strong>If you use Android&rsquo;s own backup.</strong> When it&rsquo;s turned on, your phone may include
          Outgrow&rsquo;s data in the backup it keeps in your Google account. You can turn this off in your
          phone&rsquo;s settings.
        </li>
      </ul>

      <h2>Permissions</h2>
      <p>
        Outgrow asks to send notifications, for the daily reminder. It also uses alarms and starts after a restart so
        the reminder arrives on time, and vibration for the breathing guide.
      </p>

      <h2>Deleting your data</h2>
      <p>
        Deleting a habit in the app deletes its history. Uninstalling Outgrow removes everything it stored on the phone.
        Backup files you saved stay where you put them until you delete them.
      </p>

      <h2>This website</h2>
      <p>
        The site has no analytics or advertising. It&rsquo;s hosted by Vercel, which processes standard request details
        such as your IP address in order to deliver it.
      </p>

      <h2>Questions</h2>
      <p>
        <a href={app.issues}>Ask on GitHub</a>. Posts there are public, so leave out anything personal.
      </p>
    </LegalPage>
  );
}

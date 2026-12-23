import type { Metadata } from "next";
import { LegalPage } from "@/components/legal-page";

export const metadata: Metadata = { title: "Terms of Service" };

export default function TermsPage() {
  return (
    <LegalPage title="Terms of Service" updated="31 January 2026">
      <p>
        Please read these Terms of Service (&ldquo;Terms&rdquo;, &ldquo;Terms of Service&rdquo;) carefully before using
        the Outgrow mobile application (the &ldquo;Service&rdquo;) operated by Outgrow (&ldquo;us&rdquo;,
        &ldquo;we&rdquo;, or &ldquo;our&rdquo;).
      </p>

      <h2>1. Acceptance of Terms</h2>
      <p>
        By accessing or using the Service you agree to be bound by these Terms. If you disagree with any part of the
        terms then you may not access the Service.
      </p>

      <h2>2. Use License</h2>
      <p>
        Permission is granted to download one copy of the materials (information or software) on Outgrow&rsquo;s website
        for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title.
      </p>

      <h2>3. Disclaimer</h2>
      <p>
        The materials on Outgrow&rsquo;s Service are provided on an &lsquo;as is&rsquo; basis. Outgrow makes no
        warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without
        limitation, implied warranties or conditions of merchantability, fitness for a particular purpose, or
        non-infringement of intellectual property or other violation of rights.
      </p>

      <h2>4. Limitations</h2>
      <p>
        In no event shall Outgrow or its suppliers be liable for any damages (including, without limitation, damages for
        loss of data or profit, or due to business interruption) arising out of the use or inability to use the
        materials on Outgrow&rsquo;s Service.
      </p>

      <h2>5. Governing Law</h2>
      <p>
        These Terms shall be governed and construed in accordance with the laws of India, without regard to its conflict
        of law provisions.
      </p>
    </LegalPage>
  );
}

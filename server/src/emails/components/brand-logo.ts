// Custom branding (see BRANDING.md): the logo in the email header.
//
// Templates show it as a data: URI, so the admin template preview works. Many mail
// clients block data: images, so `withBrandLogo` swaps it for an inline attachment
// (cid:) when an email is actually sent.
import { brandLogoHeight, brandLogoPngBase64, brandLogoWidth } from 'src/emails/components/brand-logo.data.js';

const cid = 'brand-logo';

export const brandLogo = {
  src: `data:image/png;base64,${brandLogoPngBase64}`,
  width: brandLogoWidth,
  height: brandLogoHeight,
  alt: 'HackSpaceLabs',
};

export const withBrandLogo = (html: string) => {
  if (!html.includes(brandLogo.src)) {
    return { html, attachments: [] };
  }

  return {
    html: html.replaceAll(brandLogo.src, () => `cid:${cid}`),
    attachments: [{ filename: 'logo.png', content: Buffer.from(brandLogoPngBase64, 'base64'), cid }],
  };
};

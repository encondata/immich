import { createTransport } from 'nodemailer';
import { brandLogo, withBrandLogo } from 'src/emails/components/brand-logo.js';
import { EmailRepository, EmailTemplate } from 'src/repositories/email.repository.js';
import { LoggingRepository } from 'src/repositories/logging.repository.js';

vi.mock('nodemailer', () => ({ createTransport: vi.fn() }));

describe('brand logo (custom branding)', () => {
  let sut: EmailRepository;

  beforeEach(() => {
    const logger = { setContext: vi.fn(), debug: vi.fn() } as unknown as LoggingRepository;
    sut = new EmailRepository(logger);
  });

  it('should show the brand logo in the email header', async () => {
    const { html } = await sut.renderEmail({
      template: EmailTemplate.TEST_EMAIL,
      data: { displayName: 'Alan Turing', baseUrl: 'http://localhost' },
      customTemplate: '',
    });

    expect(html).toContain(brandLogo.src);
    expect(html).not.toContain('immich.app/img/immich-logo');
  });

  it('should send the logo as an inline attachment, after any other attachments', async () => {
    const sendMail = vi.fn().mockResolvedValue({ messageId: 'id', response: 'ok' });
    vi.mocked(createTransport).mockReturnValue({ sendMail, close: vi.fn() } as never);

    await sut.sendEmail({
      to: 'to@example.com',
      from: 'from@example.com',
      subject: 'Subject',
      html: `<img src="${brandLogo.src}">`,
      text: '',
      smtp: { host: 'localhost' },
      imageAttachments: [{ filename: 'album-thumbnail.jpg', path: '/thumb.jpg', cid: 'album' }],
    });

    expect(sendMail).toHaveBeenCalledWith(
      expect.objectContaining({
        html: '<img src="cid:brand-logo">',
        attachments: [
          { filename: 'album-thumbnail.jpg', path: '/thumb.jpg', cid: 'album' },
          { filename: 'logo.png', content: expect.any(Buffer), cid: 'brand-logo' },
        ],
      }),
    );
  });

  it('should attach a real PNG', () => {
    const { attachments } = withBrandLogo(`<img src="${brandLogo.src}">`);

    expect(attachments[0].content.subarray(1, 4).toString()).toBe('PNG');
  });

  it('should leave emails without the logo alone', () => {
    expect(withBrandLogo('<p>hi</p>')).toEqual({ html: '<p>hi</p>', attachments: [] });
  });
});

#!/usr/bin/env python3
"""Regenerate every web logo file from branding/hsl-logo.svg.

Run from anywhere:  python3 branding/generate.py
Needs rsvg-convert (`brew install librsvg`) and macOS `sips` (for favicon.ico).
See BRANDING.md for what each output is used for.
"""

import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'branding' / 'hsl-logo.svg'
WEB_BRANDING = ROOT / 'web' / 'src' / 'lib' / 'branding'
WEB_STATIC = ROOT / 'web' / 'static'

# hsl-logo.svg holds two groups: the "H" mark (x 0-1000, y 0-934) and the wordmark.
MARK_WIDTH, MARK_HEIGHT = 1000, 934
WORDMARK_LIGHT = '<g fill="#01355D">'
WORDMARK_DARK = '<g fill="#FFFFFF">'


def mark_group(svg: str) -> str:
  return re.search(r'<g>.*?</g>', svg, re.S).group(0)


def mark_on_square(mark: str, size: int, scale: float, background: str | None) -> str:
  """The mark centred in a size x size square, filling `scale` of its width."""
  factor = size * scale / MARK_WIDTH
  dx = (size - MARK_WIDTH * factor) / 2
  dy = (size - MARK_HEIGHT * factor) / 2
  rect = f'<rect width="{size}" height="{size}" fill="{background}"/>' if background else ''
  return (
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">'
    f'{rect}<g transform="translate({dx:.2f} {dy:.2f}) scale({factor:.5f})">{mark}</g></svg>\n'
  )


def render(svg: str, target: Path, size: int) -> None:
  with tempfile.NamedTemporaryFile('w', suffix='.svg') as tmp:
    tmp.write(svg)
    tmp.flush()
    subprocess.run(['rsvg-convert', '-w', str(size), '-h', str(size), tmp.name, '-o', str(target)], check=True)


def main() -> None:
  svg = SOURCE.read_text()
  assert WORDMARK_LIGHT in svg, 'wordmark group not found in hsl-logo.svg'
  mark = mark_group(svg)
  WEB_BRANDING.mkdir(parents=True, exist_ok=True)

  # In-app logos (swapped in for @immich/ui's by the brand-logos plugin in web/vite.config.ts).
  square_mark = mark_on_square(mark, 1000, 1.0, None)
  (WEB_BRANDING / 'logo.svg').write_text(square_mark)
  (WEB_BRANDING / 'logo-inline-light.svg').write_text(svg)
  (WEB_BRANDING / 'logo-inline-dark.svg').write_text(svg.replace(WORDMARK_LIGHT, WORDMARK_DARK))

  # Browser tab, home-screen and PWA icons (same file names as upstream, replaced in place).
  (WEB_STATIC / 'icon.svg').write_text(square_mark)
  render(mark_on_square(mark, 180, 0.8, '#ffffff'), WEB_STATIC / 'apple-icon-180.png', 180)
  # Maskable icons: keep the mark inside the centre safe zone (a circle 80% wide).
  render(mark_on_square(mark, 192, 0.6, '#ffffff'), WEB_STATIC / 'manifest-icon-192.maskable.png', 192)
  render(mark_on_square(mark, 512, 0.6, '#ffffff'), WEB_STATIC / 'manifest-icon-512.maskable.png', 512)

  with tempfile.TemporaryDirectory() as tmp:
    png = Path(tmp) / 'favicon.png'
    render(square_mark, png, 48)
    subprocess.run(['sips', '-s', 'format', 'ico', str(png), '--out', str(WEB_STATIC / 'favicon.ico')],
                   check=True, capture_output=True)

  print('Branding files written.')


if __name__ == '__main__':
  main()

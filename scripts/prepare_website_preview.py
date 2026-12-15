#!/usr/bin/env python3
"""Build a non-indexable, isolated preview from the verified Pages output."""
import re
import shutil
import sys
from pathlib import Path

PREFIX = "/olympus-view-and-delete/"
PUBLIC = "https://dpolarov.github.io" + PREFIX

def prepare(source, target):
    if target.exists():
        shutil.rmtree(target)
    site = target / PREFIX.strip("/")
    shutil.copytree(source, site)
    # Keep production canonical/hreflang metadata, but make clickable navigation
    # and old language query redirects stay on the preview host.
    for page in site.rglob("*.html"):
        html = page.read_text(encoding="utf-8")
        html = re.sub(r'<a\b[^>]*>', lambda m: m.group().replace(
            'href="' + PUBLIC, 'href="' + PREFIX), html)
        html = re.sub(r'<script>\(\(\)=>\{const u=new URL\(location.href\);const map=.*?</script>',
                      lambda m: m.group().replace(PUBLIC, PREFIX).replace('new URL(map[q])','new URL(map[q], location.origin)'),
                      html, flags=re.S)
        # No production traffic or real feedback submissions from previews.
        html = re.sub(r'<script\b[^>]*src=["\'][^"\']*googletagmanager\.com/gtag/js[^"\']*["\'][^>]*>\s*</script>', '', html, flags=re.I)
        html = re.sub(r'<script>window\.dataLayer=.*?</script>', '', html, flags=re.S)
        html = re.sub(r'<!-- Cloudflare Web Analytics -->.*?<!-- End Cloudflare Web Analytics -->', '', html, flags=re.S)
        html = re.sub(r'<meta\s+name=["\']robots["\'][^>]*>', '', html, flags=re.I)
        html = html.replace("</head>", '<meta name="robots" content="noindex, nofollow"></head>', 1)
        if 'class="contact-form"' in html:
            html = html.replace("</body>", """<script>document.addEventListener('submit',e=>{if(e.target.matches('.contact-form')){e.preventDefault();e.stopImmediatePropagation();alert('Preview: feedback is not sent.');}},true);</script></body>""", 1)
        page.write_text(html, encoding="utf-8")
    (target / "_headers").write_text("/*\n  X-Robots-Tag: noindex, nofollow\n", encoding="utf-8")
    (target / "_redirects").write_text("/ /olympus-view-and-delete/ 302\n", encoding="utf-8")
    # Local HTTP servers do not understand Cloudflare redirects.
    (target / "index.html").write_text('<!doctype html><meta charset="utf-8"><meta name="robots" content="noindex,nofollow"><a href="'+PREFIX+'">Open preview</a>', encoding="utf-8")
    for lang in ("", "ru", "uk", "de", "zh-cn"):
        page = site / lang / "index.html"
        assert page.is_file(), page
        html = page.read_text(encoding="utf-8")
        assert 'content="noindex, nofollow"' in html, page
        assert 'googletagmanager.com/gtag/js' not in html, page
        assert 'static.cloudflareinsights.com/beacon.min.js' not in html, page
        assert not re.search(r'<a\b[^>]*href="' + re.escape(PUBLIC), html), page
    assert (site / "app" / "index.html").is_file()
    print("Preview prepared: all five locales and Web app; production analytics and feedback disabled.")

if __name__ == "__main__":
    prepare(Path(sys.argv[1]), Path(sys.argv[2]))

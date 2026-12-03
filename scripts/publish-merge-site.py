"""Publish only Merge Routes public pages, excluding legacy-host redirects."""
from pathlib import Path
import os, shutil, subprocess, tempfile
root = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory(prefix='merge-routes-site-') as folder:
    public = Path(folder)
    for name in ['index.html', '404.html', 'styles.css', '_headers', 'app-ads.txt', 'privacy', 'support']:
        source = root / 'store-site' / name
        if source.is_dir():
            shutil.copytree(source, public / name)
        else:
            shutil.copy2(source, public / name)
    # store-site/_redirects is for the old Classic hostname, not this project.
    subprocess.run(['wrangler', 'pages', 'deploy', str(public), '--project-name=merge-routes', '--branch=main', '--commit-dirty=true'], check=True, cwd=root)

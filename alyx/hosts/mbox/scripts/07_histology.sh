#!/bin/bash
# In-container: docker exec ibl_alyx_apache /bin/bash /home/scripts/07_histology.sh
# Submits a Globus sync of the histology server's /mnt/ibl/ to /histology/ on SDSC and exits
# without waiting for it. Authenticates with alyx's ONE Globus token in /root/.one (the
# globus CLI has no login here).
set -euo pipefail

python - <<'EOF'
import globus_sdk
from one.remote.globus import Globus

SOURCE = '3291ffa4-7ec6-11ec-9f32-ed182a728dff'  # 00_histology_panseer
DESTINATION = 'ab2d064c-413d-11eb-b188-0ee0d5d9299f'  # IBL Flatiron SDSC Data

tc = Globus('alyx', headless=True).client
# Same options as the old `globus transfer --recursive --sync-level mtime --exclude *.tif.*`
tdata = globus_sdk.TransferData(
    source_endpoint=SOURCE, destination_endpoint=DESTINATION, label='histology sync',
    sync_level='mtime', verify_checksum=True)
tdata.add_filter_rule('*.tif.*', method='exclude', type='file')
tdata.add_item('/mnt/ibl/', '/histology/', recursive=True)
task = tc.submit_transfer(tdata)
print(f"Submitted histology transfer task {task['task_id']}")
EOF

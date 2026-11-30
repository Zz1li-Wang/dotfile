SHELL := /bin/bash
.PHONY: install apply diff sync doctor update test backup
install:
	bash scripts/install.sh
apply:
	bash scripts/apply.sh
diff:
	bash -c 'source scripts/common.sh; cm diff'
sync: apply
	bash scripts/sync.sh
doctor:
	bash scripts/doctor.sh
update:
	bash scripts/update.sh
test:
	bash scripts/test.sh
backup:
	bash -c 'source scripts/common.sh; python3 scripts/backup.py'

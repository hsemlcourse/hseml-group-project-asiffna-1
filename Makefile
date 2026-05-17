.PHONY: lint test install

install:
	pip install -r requirements.txt

lint:
	flake8 src/ --max-line-length=100 --extend-ignore=E501 --exclude=.venv,__pycache__
	@echo "Lint passed!"

test:
	pytest tests/ -v

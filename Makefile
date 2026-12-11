# Define variables for the targets and output binary name
TARGETS := aarch64-unknown-linux-musl x86_64-unknown-linux-musl

# Setup phase to install necessary Rust targets
.PHONY: setup
setup:
	@for target in $(TARGETS); do \
		rustup target add $$target; \
	done


# Build the binary for all targets
.PHONY: build
build: setup
	cargo install cargo-binstall
	cargo binstall cargo-lambda --no-confirm
	@for target in $(TARGETS); do \
		cargo lambda build --release --extension --target $$target; \
	done

# Clean build artifacts
.PHONY: clean
clean:
	cargo clean
	git ls-files --others --ignored --exclude-standard --directory | sed 's:/$$::' | while IFS= read -r path; do \
		if git check-attr --all -- "$$path" | grep -q ': clean: keep$$'; then \
			echo "keep $$path"; \
		elif [ "$(DELETE)" = 1 ]; then \
			echo "remove $$path"; rm -rf -- "$$path"; \
		else \
			echo "would remove $$path"; \
		fi; \
	done

# Deploy the Lambda function to AWS
.PHONY: deploy
deploy: build
	cargo lambda deploy --extension

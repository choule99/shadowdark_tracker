
git:

	git gc --aggressive
	git fetch --all --prune

setup:

	brew bundle install
	brew upgrade
	brew cleanup
	brew autoremove
	mint bootstrap

lint:

	mint run --no-install realm/SwiftLint  --config .swiftlint.yml --quiet

format:

	xcodegen generate --spec ./project.yml
	mint run --no-install nicklockwood/SwiftFormat . --config .swiftformat --quiet
	mint run --no-install realm/SwiftLint  --config .swiftlint.yml --fix --quiet


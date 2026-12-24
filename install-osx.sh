#!/bin/bash

# Settup Mac OS X
# if you want to get this script from github, to install git, you need to install command line tools with xcode-select --install

# Move on directory of this script
DIR=$(dirname $0)
cd $DIR


echo ""
unset input
echo "###  Do you want to do? "
echo "##   1 - Install Command Line Tools in MacOS"
echo "##   2 - Install Homebrew, Oh my zsh and my terminal env (emacs, tmux, fzf, kitty, etc.)"
echo "##   3 - Install xcodes (via brew)"
echo "##   4 - Setup iOS environment* (require Xcode & Homebrew)"
echo "##   5 - Install ruby env to iOS development"
echo "##   6 - Setup MacOS & Install softwares with cask & mas"
printf "##   >   "
read input
echo ""
echo ""



# Install Command Line Tools in MacOS
if [[ $input == 1 ]]; then 



	# install command line tools and ask before if you need it
	unset input
	echo "Have you already install command line tools? [y/n]"
	read input
	if [[ $input != y && $input != Y ]];
	then 

		xcode-select --install
		    
		unset input
		#while [[ ! ${input} = y ]]; do
		while [[ ${input} != y && $input != Y ]]; do
		    echo "Have you finished to install command line tools? [y/n]"
    	read input
	done
	#echo "Xcode is installed :  ${input}"
	#echo "Xcode is installed :  $input"

	echo 'command line tools is installed'
	fi



# Install brew / oh my zsh / terminal env
elif [[ $input == 2 ]]; then 


    
    # install Homebrew
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"

    tmp=$(brew -v)
    echo '$tmp installed'

    
    # Inception:: install a new OS ¯\_(ಥ‿ಥ)_/¯ 
    brew install emacs
    brew services start emacs
    echo ""
    echo "------------ Emacs ------------"
    echo "to enable package manager (MELPA) in emacs run:"
    echo "M-x package-refresh-contents or M-x package-list-packages to ensure that Emacs has fetched the MELPA package list"
    echo "before you can install packages with M-x package-install"
    echo ""
    echo "-------------------------------"
    echo ""

    
    # install oh my zsh
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

    wait
    
    # add brew to zshrc
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> $HOME/.zshrc


    # add git alias config
    # Keep to copy gitconfig instead to add in dotfiles
    # 'coz when you add [maintenance]
    # $ git maintenance start ~/workspaces/repo_folder
    # your .gitconfig depend of the project your listen with maintenance
    cp .gitconfig $HOME/.gitconfig

    
    # helper for regexp and fzf search in terminal
    brew install tre

    
    echo "install oh my zsh plugins"
    cd $HOME/.oh-my-zsh/custom/plugins
    git clone https://github.com/zsh-users/zsh-completions.git
    git clone https://github.com/zsh-users/zsh-autosuggestions.git
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git
    # fzf-tab — fzf-driven completion narrowing (added 2026-06-24, required for `shi <verb><TAB>`)
    git clone https://github.com/Aloxaf/fzf-tab.git
    cd $DIR
    echo "Apply installed omz pluglins in .zshrc"

    echo "" >> $HOME/.zshrc
    echo "# add zsh-completions to source path of zsh\n" >> $HOME/.zshrc
    echo "fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src" >> $HOME/.zshrc
    # replace plugins in ~/.zshrc with sed :
    # plugins=(
    #   git
    #   // zsh-completions # rm because doesn't work cf. https://github.com/zsh-users/zsh-completions/issues/603
    #   zsh-autosuggestions
    #   zsh-syntax-highlighting
    #   fzf-tab     # fzf-driven completion narrowing (shi <verb><TAB> uses this)
    # )
    sed -i '' -e 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting fzf-tab)/g' $HOME/.zshrc

    # === Shikki CLI completion (added 2026-06-24 — day-1 operator requirement) ===
    # The `shi` binary's verb tree (~360 verbs, 92+ verbs added since May 2026) needs zsh
    # compdef installed at $HOME/.shikki/etc/zsh/completions/_shi for `shi <verb><TAB>` to work.
    # `shi ship --dev` should regenerate this on every build (see spec
    # shi-ship-dev-release-rebuild-and-install-2026-06-24). For first install we just add the
    # fpath line and fzf-tab zstyle config; the _shi file itself comes from `shi completion zsh`
    # OR is shipped by the shikki kernel install step.
    echo "" >> $HOME/.zshrc
    echo "# === Shikki CLI completion (added 2026-06-24) ===" >> $HOME/.zshrc
    echo "fpath=(~/.shikki/etc/zsh/completions \$fpath)" >> $HOME/.zshrc
    echo "autoload -Uz compinit && compinit -i" >> $HOME/.zshrc
    echo "zstyle ':completion:*' menu no" >> $HOME/.zshrc
    echo "zstyle ':fzf-tab:*' switch-group '<' '>'" >> $HOME/.zshrc
    echo "# === End Shikki CLI completion ===" >> $HOME/.zshrc
    
    
    # Set default editor
    echo '\n# Setup default code editors' >> $HOME/.zshrc
    echo 'export EDITOR=emacs' >> $HOME/.zshrc
    echo 'export VISUAL="$EDITOR"' >> $HOME/.zshrc

    # TERM + kitty/kitten wrappers — tmux-aware so re-attachments from
    # non-Kitty terminals (Blink.sh on iPad, etc.) don't break ssh.
    # See: zshrc patch 2026-06-26 — KITTY_PID/KITTY_WINDOW_ID error fix.
    cat >> $HOME/.zshrc <<'ZSHRC_KITTY'

# Fix Blink.sh TERM — only set kitty if we're actually in Kitty
case "$TERM" in
    dumb|"") export TERM=xterm-256color ;;  # Blink.sh fallback
    xterm-kitty)
        # Only enable kitten wrappers when DIRECTLY in Kitty (no tmux layer).
        # tmux preserves TERM=xterm-kitty across re-attachments from non-Kitty
        # terminals (e.g. Blink.sh on iPad), where kitten ssh fails with
        # "Incorrect request id … expecting the KITTY_PID_KITTY_WINDOW_ID".
        if [[ -z "$TMUX" ]]; then
            alias ssh="kitty +kitten ssh"
            alias icat="kitten icat"
        fi
        ;;
esac
ZSHRC_KITTY

    
    # use GNU stow to create symlinks of dotfiles in home directory
    brew install stow
    cd dotfiles && stow -t ~/ . && cd ../

    # Claude Code status line (context, model, cost, rate limits, subagents)
    ./scripts/install-claude-statusline.sh

    
    # Install terminal tools
    brew install tmux
    # with stow you don't need to copy this dotfile anymore
    # cp .tmux.conf $HOME/.tmux.conf
    # enable copy and paste in tmux
    brew install reattach-to-user-namespace

    # Minimal tmux setup (install tmux package manager + source new conf)
    # set-environment -g TMUX_PLUGIN_MANAGER_PATH '~/.config/tmux/plugins/'
    echo "" >> $HOME/.zshrc
    echo "# Export tmux env variables" >> $HOME/.zshrc
    echo "export TMUX_PLUGIN_MANAGER_PATH='~/.config/tmux/plugins'" >> $HOME/.zshrc
    # add in backup the plugins system in .tmux.conf file
    # git clone https://github.com/tmux-plugins/tpm ${TMUX_PLUGIN_MANAGER_PATH}/tpm
    tmux source ~/.config/tmux/.tmux.conf
    tmux set-option -g display-time 4000

    
    # Generaly you can add XDG_CONFIG_HOME ▶︎ ~/Library/Preferences/
    echo "" >> $HOME/.zshrc
    echo "# Export default linux equivalent env variables" >> $HOME/.zshrc
    echo 'export XDG_CONFIG_HOME="$HOME/.config"' >> $HOME/.zshrc
    echo 'export XDG_DATA_HOME="$HOME/.local/share"' >> $HOME/.zshrc
    echo 'export XDG_STATE_HOME="$HOME/.local/state"' >> $HOME/.zshrc
    echo 'export XDG_CACHE_HOME="$HOME/.cache"' >> $HOME/.zshrc

    # add a sym link of your tmux conf file for tpm was working
    ln -s ~/.config/tmux/.tmux.conf "$XDG_CONFIG_HOME/tmux/tmux.conf"
    
    # tools.sh is my custom tools like tmux function
    # with stow you don't need to copy this script anymore
    # cp .tools.sh $HOME/dotfiles/tools.sh
    echo "" >> $HOME/.zshrc
    echo "# link .tools.sh with zsh func" >> $HOME/.zshrc
    echo 'source ~/.config/scripts/tools.sh' >> $HOME/.zshrc

    
    brew install bat
    echo "" >> $HOME/.zshrc
    echo "# Replace cat with bat" >> $HOME/.zshrc
    echo 'alias cat="bat --paging=never --plain"' >> $HOME/.zshrc
    echo 'export BAT_THEME="Catppuccin Frappe"' >> $HOME/.zshrc
    mkdir -p "$(bat --config-dir)/themes"
    # Maybe at this point you need to install wget first
    wget -P "$(bat --config-dir)/themes" https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Frappe.tmTheme
    bat cache --build

    
    # brew install wget2
    brew install fzf # Require zsh
    # Set up fzf key bindings and fuzzy completion
    echo "" >> $HOME/.zshrc
    echo "# Set up fzf key bindings and fuzzy completion" >> $HOME/.zshrc
    echo 'source <(fzf --zsh)' >> $HOME/.zshrc
    
    # install thefuck to auto fix typo in cli
    # you have custom alias with ff in tools.sh
    brew install thefuck
    echo "" >> $HOME/.zshrc
    echo "# thefuck alias binding => fuck()" >> $Home/.zshrc
    echo 'eval $(thefuck --alias)' >> $HOME/.zshrc

    
    # install btop => a better htop
    brew install btop

    
    # install my new terminal ? => alacritty
    # brew install alacritty

    
    # install my new terminal ? => kitty
    brew install kitty

    # Nerd Font — required for powerline arrows and dev icons in tmux/starship
    brew install --cask font-jetbrains-mono-nerd-font


    # helper for see tree in terminal | can open result in $EDITOR with eXX
    # brew install tree
    brew install tre-command
    echo "" >> $HOME/.zshrc
    echo "# Add tree helper called tre | can open result in $EDITOR with eXX" >> $HOME/.zshrc
    echo 'tre() { command tre "$@" -e && source "/tmp/tre_aliases_$USER" 2>/dev/null; }' >> $HOME/.zshrc
    echo 'source /tmp/tre_aliases_$USER' >> $HOME/.zshrc


    # Headless browsers for web automation / scraping / JS-rendered pages.
    # Per shikki golden rule [[no-chromium-use-lightpanda-or-playwright-2026-06-30]]:
    # NEVER use Chromium / Google Chrome headless — drags telemetry + 400MB binary + macOS extension prompts.
    # Lightpanda first (Zig-based, ~2MB, sovereign), Playwright as multi-engine fallback.
    brew install lightpanda-io/browser/lightpanda
    # Playwright is npm-installed per-project; global helper for ad-hoc work:
    # npm install -g playwright && npx playwright install


    # Create workspaces and add symlinks to go fast to xcode folders (cd ~/.wsx)

    mkdir -p ~/Documents/Workspaces/xcode
    ln -s ~/Documents/Workspaces/ ~/.ws
    ln -s ~/Documents/Workspaces/xcode/ ~/.wsx
    echo "Symlinks to Wokspaces added to env (~/.ws & ~/.wsx)"
    
    
    # When you setup your project with a git repo for daily tasks
    # go to project forlder
    # launch $ git maintenance start
    # now git prefetch automatically the remote code
    echo ""
    echo "------------------------------------------------"
    echo ""
    echo "------------------- Tips -----------------------"
    echo ""
    echo "To track a project with git in your daily flow"
    echo "Move to the root project & use git maintenance:"
    echo ""
    echo "$ cd ~/wsx/plop && git maintenance start"
    echo ""
    echo "------------------------------------------------"
    echo "------------------------------------------------"
    echo ""

    
    # source updated .zshrc file
    source $HOME/.zshrc
    wait

    # === W2: shikki-dev signing certificate bootstrap ===
    # Provisions a self-signed Code Signing cert named "shikki-dev" in the
    # login keychain BEFORE the first `make install` run, so the binary gets a
    # stable codesign identity from day one — no background-item notification
    # spam on every rebuild.
    # Relies on setup-dev-signing.sh from the shikki repo (W1 PR #110).
    # The script is idempotent: re-running install-osx.sh is safe.
    # Resolved, never hardcoded (operator review PR #1): ~/.config/scripts first
    # (this repo's dotfiles, symlinked above), then the real shikki checkout.
    SHIKKI_SIGNING_SCRIPT=""
    for candidate in \
        "$HOME/.config/scripts/setup-dev-signing.sh" \
        "${SHIKKI_ROOT:-$HOME/.shikki}/workspaces/shikki-io/projects/shikki/scripts/setup-dev-signing.sh"
    do
        if [ -f "$candidate" ]; then
            SHIKKI_SIGNING_SCRIPT="$candidate"
            break
        fi
    done

    # Re-check with [ -f ] at the call site: the candidate was resolved above, but a
    # broken symlink or a dotfiles relink between resolution and invocation would make
    # the exec fail with a bare "command not found" instead of the runbook below.
    if [ -n "$SHIKKI_SIGNING_SCRIPT" ] && [ -f "$SHIKKI_SIGNING_SCRIPT" ]; then
        echo "[install-osx] Bootstrapping shikki-dev signing certificate..."
        echo "[install-osx]   using: $SHIKKI_SIGNING_SCRIPT"
        "$SHIKKI_SIGNING_SCRIPT" || {
            echo "[install-osx] WARNING: shikki-dev cert bootstrap failed (non-fatal)"
            echo "[install-osx]   Manually run: $SHIKKI_SIGNING_SCRIPT"
            echo "[install-osx]   Then rebuild shikki so binaries are signed with it."
        }
    else
        echo "[install-osx] WARNING: setup-dev-signing.sh not found."
        echo "[install-osx]   Looked in: ~/.config/scripts/ and the shikki workspace checkout."
        echo "[install-osx]   Link your dotfiles (adds ~/.config/scripts) or clone shikki, then re-run."
    fi
    # === end W2 ===

    echo 'command line tools is installed'



# Install xcodes (require Homebrew)
elif [[ $input == 3 ]]; then 


    # install xcodes
    # Old => brew install --cask xcodes
    brew install xcodes-app
    open /Applications/Xcodes.app


# Setup iOS environment* (require Xcode & Homebrew)
elif [[ $input == 4 ]]; then 



    # install VSCode
    brew install --cask vscodium

    # !! Don't install this if it not mandatory
    # install IOS environment with cocoapods
    # update ruby gem
    # sudo gem update -n /usr/local/bin --system

    # !! Don't install this if it not mandatory
    # install fastlane
    # brew install fastlane

    echo "install Xcode environnement"

    # Display the building time on xcode HUD
    defaults write com.apple.dt.Xcode ShowBuildOperationDuration YES

    # !! Don't install this if it not mandatory
    # install carthage
    # brew install carthage

    # !! Don't install this if it not mandatory
    # install cocoapods
    # sudo gem install -n /usr/local/bin cocoapods # Doesn't work in time from macOS Catalina (10.15.x)
    # brew install cocoapods 
    # clone the repository on ~/.cocoapods/
    # pod setup
    # wait

    # install sourcery
    brew install sourcery

    # install command-line to generate your project’s documentation 
    # gem install jazzy

    # install SwiftLint to enforce Swift style and conventions
    brew install swiftlint

    # !! Don't install this if it not mandatory
    # install bundle exec
    # sudo gem install -n /usr/local/bin bundler

    # install xcpretty
    sudo gem install -n /usr/local/bin xcpretty



# Install ruby env to iOS development
elif [[ $input == 5 ]]; then 



    # install Fastlane
    brew install fastlane

    # move in project folder
    cd ~/.wsx/iOS-Project-Folder

    # install ruby env
    brew install rbenv ruby-build && rbenv install

    # check version installed
    rbenv version
    which -a bundle
    ruby --version
    rbenv which bundle

    # add rbvend to your profile (zsh here)
    echo 'eval "$(rbenv init -)"' >> $HOME/.zshrc
    source ~/.zshrc
    gem install bundler



# Install softwares with cask
elif [[ $input == 6 ]]; then



	# Settup animation duration to apply expose
	defaults write com.apple.dock expose-animation-duration -float 0.1
	defaults write com.apple.Dock autohide-delay -float 0
	killall Dock

	# Allow the selection of text on QuickLoock
	defaults write com.apple.finder QLEnableTextSelection -bool true && killall Finder

	# Allow Apple crash reports like notifications
	defaults write com.apple.CrashReporter UseUNC 1

	# ─── Trusted casks: skip Gatekeeper quarantine xattr ───────────────────
	# Every cask installed in this section comes from a publisher I personally
	# verified in this repo (sbarex, MonitorControl org, leits, XcodesOrg,
	# VSCodium, rectangleapp, handbrake.fr, wwdc.io, etc.). Audit re-run
	# 2026-06-21: all upstream homepages still point to their original
	# author/org — no ownership drift since each was added.
	# Setting this once means: no per-line --no-quarantine; no right-click
	# "Open Anyway" dance after macOS Sequoia/Tahoe Gatekeeper tightening;
	# QuickLook plugins load instead of silently no-op'ing.
	export HOMEBREW_CASK_OPTS='--no-quarantine'

	# Last Warning about brew
	# Warning: Some installed casks are deprecated or disabled.
	# You should find replacements for the following casks:
	# alacritty
	# provisionql
	# qlmarkdown
	# syntax-highlight

	echo "install quicklook plugin"
	brew install syntax-highlight
	# Setup > Render HTML + Light theme > neovim (dark) + Dark theme > Base 16 Rebecca
	brew install qlmarkdown

	# brew install qlcolorcode       # Seems not working on Apple Silicon m1+
	# brew install qlstephen         # Not working anymore (Apple m1+)
	# brew install quicklook-json    # Not working anymore (Apple m1+)
	# brew install qlprettypatch     # Replaced by Syntax Highlight
	brew install quicklook-csv
	# brew cask install betterzipql # Error: Cask 'betterzipql' is unavailable: No Cask with this name exists.
	brew install suspicious-package
	brew install apparency
	brew install provisionql
	brew install qlvideo
	# brew install asset-catalog-tinkerer # app to extract Assets Catalog of Xcode
	wait

	echo "install of my softs throught cask"
	brew install slack
	brew install ungoogled-chromium # old > eloston-chromium
#	brew cask install srware-iron
#	brew cask install firefox
	brew install handbrake
	brew install rectangle // swift version of spectacle
	brew install MonitorControl
	brew install meetingbar
#	brew cask install steam
#	brew install sublime-text
#	brew install textmate
	brew install vlc
#	brew install beardedspice
#	brew install spotify
#	brew install spotify-notifications
	# brew cask install spotifree
	brew install istat-menus
#	brew install stats # open source alternative to istat-menus
	brew install onyx
	brew install postman
#	brew cask install sequential
	brew install wwdc
#	brew cask install transmit
#	brew cask install aerial
#	brew cask install flixtools
#	brew cask install motrix
	brew install coconutbattery
#	brew cask install wintertime
	brew install finetune
	brew install caffeine
	wait

	# ─── Post-install Gatekeeper cleanup ───────────────────────────────────
	# Strip com.apple.quarantine xattr from anything that slipped through
	# (e.g., MAS apps installed below, manually-dragged .app bundles, or
	# casks installed before HOMEBREW_CASK_OPTS was exported in this run).
	# Then reset QuickLook so the new generators are picked up.
	echo "strip quarantine xattr from /Applications + reload QuickLook"
	sudo xattr -dr com.apple.quarantine /Applications 2>/dev/null || true
	xattr -dr com.apple.quarantine ~/Library/QuickLook 2>/dev/null || true
	qlmanage -r >/dev/null 2>&1
	qlmanage -r cache >/dev/null 2>&1
	killall Finder 2>/dev/null || true

	echo "install of my softs throught mas"
	brew install mas
	mas install 425424353  # identifier of The Unarchiver     (4.2.0)
	mas install 736189492  # Notability                       (4.2.4)
	mas install 1330801220 # Paste JSON as Code • quicktype   (8.2.22)
	mas install 1381004916 # Discovery - DNS-SD Browser       (2.0.3)
#	mas install 1380446739 # InjectionIII                     (1.8)
#	mas install 1102494854 # System Designer                  (4.4.0)
	mas install 824183456  # Affinity Photo                   (1.8.1)
	mas install 824171161  # Affinity Designer                (1.8.1)
	mas install 461369673  # VOX: MP3 & FLAC Music Player     (3.3.17)
	mas install 1475387142 # Tailscale (Headscale-compat WireGuard client, no sudo) — FR-sovereign self-hosted coordinator at vpn.obyw.one
	# TODO: Add my new tools of productivity
#	mas lucky "Planny 3 Listes intelligentes"
	mas lucky "Tot"
	wait
	
	brew update && brew upgrade && brew cleanup
	wait



else



	echo "I don't understand your choice..."
	echo ""
	echo "###  :("
	echo ""



fi

unset input
exit 0

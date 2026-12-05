# ~/.profile: executed by Bourne-compatible login shells.
cd ~
rm -rf .bash_history

if [ "$BASH" ]; then
  if [ -f ~/.bashrc ]; then
    . ~/.bashrc
  fi
fi

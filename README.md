Archey for macOS
================

A system information script for macOS. It is a single Bash script that only uses tools that ship with the system.

```
$ archey --offline

                  ###
                ####
                ###                   User: josh
       ####### ##  #######            Hostname: macbook-pro
     ######################           Version: macOS 26.1 Tahoe
    #####################             Kernel: Darwin 25.1.0 arm64
    ####################              Uptime: 4 days, 13 hours
    ####################              Shell: /bin/zsh
    #####################             Terminal: xterm-256color ghostty
     ######################           CPU: Apple M1 Pro
      ####################            Memory: 16 GB
        ################              Disk Used: 42%
         ####     #####               Battery: 56%
```

Installation
------------
    $ git clone https://github.com/joshfinnie/archey-osx.git
    $ cd archey-osx
    $ sudo mkdir -p /usr/local/bin
    $ sudo ln -s "$PWD/bin/archey" /usr/local/bin/archey
    $ archey

Options
-------
| Option            | Description                         |
| ----------------- | ----------------------------------- |
| `-c`, `--color`   | Turn color on                       |
| `-o`, `--offline` | Disable the public IP address check |
| `-l`, `--localip` | Show the local IP address           |
| `-v`, `--version` | Show the version                    |
| `-h`, `--help`    | Show the help                       |

By default, archey asks OpenDNS for your public IP addresses and caches the answer for six hours in `~/.cache/archey` (or `$XDG_CACHE_HOME/archey`). Use `--offline` to skip the lookup.

Development
-----------
    $ shellcheck bin/archey test/archey_test.sh
    $ test/archey_test.sh

The script has to run on Bash 3.2, the version that ships with macOS.

Thanks
------
Thanks to the original developer of Archey, [djmelik](https://github.com/djmelik/archey).
And to [onlythefinestwilldo](https://github.com/onlythefinestwilldo/Quality.Junk) for the idea of a bash script for OS X.

License
-------
Copyright (c) 2012 Josh Finnie

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

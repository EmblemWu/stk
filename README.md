# stk: Terminal Send to Kindle for macOS


## Dependences

- have installed and logind in Kindle for Mac；  

## Installation(if you had brew installed yet)
```bash
swift build -c release
sudo install -m 755 .build/release/stk /opt/homebrew/bin/stk
```

## Usage

```bash
stk <FILE_PATH> [More files...]
```



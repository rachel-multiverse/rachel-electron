#!/usr/bin/env python3
"""Static regression checks for the real Electron WiFi cartridge."""
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
EQUATES = (ROOT / "src/equates.asm").read_text()
SOURCE = (ROOT / "src/net/wifi.asm").read_text()
def test_elkwifi_uart_contract() -> None:
    assert "WIFI_UART_RHR = $FC30" in EQUATES
    assert "WIFI_UART_LSR = $FC35" in EQUATES
    assert "SERIAL_TDRE   = %00100000" in EQUATES
    assert "STA WIFI_UART_DLL" in SOURCE
    assert 'EQUS "AT+CIPSTART="' in SOURCE
    assert 'EQUS "AT+CIPSEND=64"' in SOURCE
    assert 'EQUS "RACH"' in SOURCE
if __name__ == "__main__":
    test_elkwifi_uart_contract()
    print("Electron WiFi transport checks passed")

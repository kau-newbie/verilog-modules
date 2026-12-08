# Verilog HDL Modules

간단한 모듈 이것저것 올리는 겸, 지수랑 log 함수 지원하는 계산기까지 달려보자.

## List

### Adder
> so easy to implemet. 

위치: `fixed-point-adder-n-multiplier/`

### Multiplier
> partial product (중간 누적합) 방식으로 구현.

위치: `fixed-point-adder-n-multiplier/`

### Decoder(7-segments display)
> DE10-Lite의 6개 7-segments display를 기준. hex(16진수)로 표기한다. neg는 음수를 - 기호와 절댓값으로 표현한다.
> - `decoder_hexadisplay.v`
> - `decoder_hexadisplay_support_neg.v`
>
> (2026.12.04) 10진수 7-segments display도 추가했다. neg ver.처럼 음수를 - 기호와 절댓갑으로 표현한다.
> - `decoder_hexadisplay_dec.v`

![decoder-seg7](/images/decoder_schema.drawio.png)

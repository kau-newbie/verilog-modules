# exp & log_2X

## exp

- signed 입력
- 단, x는 (-inf,0]이다.
> 이렇게 해야 e^x가 (0,1]값으로 나온다.
- 근사값이 나온다.
- combinational logic이다.

## log_2X ($\log_2{X}$)

- Unsigned를 가정함.
- 입력은 Um.n (m+n=5, m,n>=0)
- output이자 중간 계산 저장 레지스터는 하나로 간소화했다.

아래는 FSM, schema이다.

![Moore Machine FSM](/simple_circuits/exp-n-log/imgs/log2x_fsm.drawio.png)

![schema]()


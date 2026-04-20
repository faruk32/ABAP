CLASS zsd_datetime_difference DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

METHODS: day_cal
  IMPORTING
    DATE1 TYPE D
    TIME1 TYPE T
    DATE2 TYPE D
    TIME2 TYPE T
  EXPORTING
    DATEDIFF TYPE P
    TIMEDIFF TYPE P
    EARLIEST TYPE C.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZSD_DATETIME_DIFFERENCE IMPLEMENTATION.


  METHOD day_cal.


  DATA: D1 TYPE D, D2 TYPE D, T1 TYPE T, T2 TYPE T.
*  DATA: TIMEDIFF TYPE T.
  FIELD-SYMBOLS: <H> TYPE ANY, <M> TYPE ANY, <S> TYPE ANY.


DATA: DAYDIFF TYPE P,
      HOURDIFF TYPE P.

* Which date/time is earlier ?
  IF DATE1 > DATE2.
    EARLIEST = '2'.
  ELSEIF DATE2 > DATE1.
    EARLIEST = '1'.
  ELSE.
    IF TIME1 > TIME2.
      EARLIEST = '2'.
    ELSEIF TIME2 > TIME1.
      EARLIEST = '1'.
    ELSE.
*---- Both are equal
      EARLIEST = '0'.
      DAYDIFF = 0.
      HOURDIFF = 0.
      EXIT.
    ENDIF.
  ENDIF.
* Assign dates / times and swap it if necessary
  IF EARLIEST = '1'.
    D1 = DATE1.
    T1 = TIME1.
    D2 = DATE2.
    T2 = TIME2.
  ELSE.
    D1 = DATE2.
    T1 = TIME2.
    D2 = DATE1.
    T2 = TIME1.
  ENDIF.
* Calculate hours difference
  TIMEDIFF = T2 - T1.
  ASSIGN TIMEDIFF+0(2) TO <H>.
  ASSIGN TIMEDIFF+2(2) TO <M>.
  ASSIGN TIMEDIFF+4(2) TO <S>.
  HOURDIFF = <H> + ( <M> / 60 ) + ( <S> / 3600 ).
* If no date difference then exit
  IF D2 = D1.
    DAYDIFF = 0.
    EXIT.
  ENDIF.
* Check for time underflow and correct second date
  IF TIMEDIFF > T2.
    D2 = D2 - 1.
  ENDIF.
* Calculate date difference
  DAYDIFF = D2 - D1.


  ENDMETHOD.
ENDCLASS.

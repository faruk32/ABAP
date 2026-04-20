CLASS zcl_otsurg_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_OTSURG_HANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_flag TYPE c LENGTH 1.

    IF lv_flag = 'X'.
      SELECT  * FROM zpatbh_ot WHERE currentdate IS INITIAL
      INTO TABLE @DATA(lt_patbh_ot).
      SELECT  * FROM zpatbh_bed WHERE currentdate IS INITIAL
      INTO TABLE @DATA(lt_patbh_bed).
      SELECT  * FROM zpatbh_doc WHERE currentdate IS INITIAL
      INTO TABLE @DATA(lt_patbh_doc).
      SELECT  * FROM zpatbh_spr WHERE currentdate IS INITIAL
      INTO TABLE @DATA(lt_patbh_spr).
      SELECT  * FROM zpatbh_pharma WHERE currentdate IS INITIAL
      INTO TABLE @DATA(lt_patbh_pharma).
      SELECT  * FROM zpatbh_pharrfnd WHERE currentdate IS INITIAL
      INTO TABLE @DATA(lt_patbh_pharrfnd).

      DELETE zpatbh_bed FROM TABLE @lt_patbh_bed.
      DELETE zpatbh_doc FROM TABLE @lt_patbh_doc.
      DELETE zpatbh_spr FROM TABLE @lt_patbh_spr.
      DELETE zpatbh_ot FROM TABLE @lt_patbh_ot.
      DELETE zpatbh_pharma FROM TABLE @lt_patbh_pharma.
      DELETE zpatbh_pharrfnd FROM TABLE @lt_patbh_pharrfnd.

      DATA: lv_ipdbill TYPE zpatbh_ot-ipdbill.

      IF lv_ipdbill IS NOT INITIAL.
        SELECT * FROM zpatbh_ot WHERE ipdbill = @lv_ipdbill
        INTO TABLE @DATA(lt_patbh_ot_del).
        DELETE zpatbh_ot FROM TABLE @lt_patbh_ot_del.
      ENDIF.
    ENDIF.
    out->write( 'Done...' ).
  ENDMETHOD.
ENDCLASS.

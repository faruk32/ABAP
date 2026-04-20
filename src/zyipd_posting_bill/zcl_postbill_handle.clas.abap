CLASS zcl_postbill_handle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_POSTBILL_HANDLE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_patient TYPE zpatient_id.
    DATA: lv_ipdbill TYPE zipd_bill.

*select * FROM zipd_postingbill
*where
    SELECT * FROM zpobh_bed
    WHERE currentdate IS INITIAL
    INTO TABLE @DATA(lt_bed_del).
    DELETE zpobh_bed FROM TABLE @lt_bed_del.
    SELECT * FROM zpobh_doc
    WHERE currentdate IS INITIAL
    INTO TABLE @DATA(lt_doc_del).
    DELETE zpobh_doc FROM TABLE @lt_doc_del.
    SELECT * FROM zpobh_ot
    WHERE currentdate IS INITIAL
    INTO TABLE @DATA(lt_ot_del).
    DELETE zpobh_ot FROM TABLE @lt_ot_del.
    SELECT * FROM zpobh_spr
    WHERE currentdate IS INITIAL
    INTO TABLE @DATA(lt_spr_del).
    DELETE zpobh_pharma FROM TABLE @lt_spr_del.
    SELECT * FROM zpobh_pharma
    WHERE currentdate IS INITIAL
    INTO TABLE @DATA(lt_pharma_del).
    DELETE zpobh_pharma FROM TABLE @lt_pharma_del.
    SELECT * FROM zpobh_pharrfnd
    WHERE currentdate IS INITIAL
    INTO TABLE @DATA(lt_pharrfnd_del).
    DELETE zpobh_pharrfnd FROM TABLE @lt_pharrfnd_del.

    SELECT * FROM zpobh_bed
    WHERE ipdbill = @lv_ipdbill

    INTO TABLE @DATA(lt_bed_del2).
    DELETE zpobh_bed FROM TABLE @lt_bed_del2.
    out->write( 'Done' ).
  ENDMETHOD.
ENDCLASS.

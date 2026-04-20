CLASS zcl_adjust_patient_bill_key DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ADJUST_PATIENT_BILL_KEY IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    " Delete Draft Table """""""""""""""""""""""""""""""
    SELECT * FROM zipd_pobill_dt INTO TABLE @DATA(lt_pobillhdrdt).
    DELETE zipd_pobill_dt FROM TABLE @lt_pobillhdrdt.
    SELECT * FROM zipd_pbil_headdt INTO TABLE @DATA(lt_pbillheaddt).
    DELETE zipd_pobill_dt FROM TABLE @lt_pbillheaddt.

    " Recreate table """"""""""""""""""""""""""""""""""""""""""""""""""""

    SELECT * FROM zipd_fbill_hdr INTO TABLE @DATA(lt_patbillhdr).
    SORT lt_patbillhdr BY patient_id ipd_bill.
*  select * from zbill_head_item INTO table @data(lt_patbillhead).
    DATA lv_ipdbill_i TYPE i.
    lv_ipdbill_i = 5000000.
    DATA lv_ipdbill TYPE zipd_fbill_hdr-ipd_bill.
*    lv_ipdbill =
    DELETE zipd_fbill_hdr FROM TABLE @lt_patbillhdr.
    LOOP AT lt_patbillhdr ASSIGNING FIELD-SYMBOL(<ls_patbillhdr>).
      SELECT * FROM zbill_head_item
      WHERE patient_id = @<ls_patbillhdr>-patient_id
      AND ipd_bill = @<ls_patbillhdr>-ipd_bill
      INTO TABLE @DATA(lt_patbillhead).
*      DELETE zbill_head_item FROM TABLE @lt_patbillhead.
      " Correcting IPD Bill.
      <ls_patbillhdr>-ipd_bill = 'IP' && lv_ipdbill_i.
      LOOP AT lt_patbillhead ASSIGNING FIELD-SYMBOL(<ls_patbillhead>).
        <ls_patbillhead>-ipd_bill = <ls_patbillhdr>-ipd_bill.
        <ls_patbillhead>-patient_id = <ls_patbillhdr>-patient_id.
      ENDLOOP.
      MODIFY zbill_head_item FROM TABLE @lt_patbillhead.
      lv_ipdbill_i += 1 .
    ENDLOOP.
    MODIFY zipd_fbill_hdr FROM TABLE @lt_patbillhdr.
    out->write( 'Done...' ).
  ENDMETHOD.
ENDCLASS.

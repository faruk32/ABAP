CLASS zcl_adjust_post_bill_key DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ADJUST_POST_BILL_KEY IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    " Delete Draft Table """""""""""""""""""""""""""""""
    SELECT * FROM zipd_pobill_dt INTO TABLE @DATA(lt_pobillhdrdt).
    DELETE zipd_pobill_dt FROM TABLE @lt_pobillhdrdt.

    SELECT * FROM zipd_pbil_headdt INTO TABLE @DATA(lt_pbillheaddt).
    DELETE zipd_pobill_dt FROM TABLE @lt_pbillheaddt.

    SELECT * FROM zpobh_bed_dt INTO TABLE @DATA(lt_zpobh_bed_dt).
    DELETE zpobh_bed_dt FROM TABLE @lt_zpobh_bed_dt.

    SELECT * FROM zpobh_doc_dt INTO TABLE @DATA(lt_zpobh_doc_dt).
    DELETE zpobh_doc_dt FROM TABLE @lt_zpobh_doc_dt.

    SELECT * FROM zpobh_spr_dt INTO TABLE @DATA(lt_zpobh_spr_dt).
    DELETE zpobh_spr_dt FROM TABLE @lt_zpobh_spr_dt.

    SELECT * FROM zpobh_pharmadt INTO TABLE @DATA(lt_zpobh_pharma_dt).
    DELETE zpobh_pharmadt FROM TABLE @lt_zpobh_pharma_dt.

    SELECT * FROM zpobh_pharrfndt INTO TABLE @DATA(lt_zpobh_pharrfnd_dt).
    DELETE zpobh_pharrfndt FROM TABLE @lt_zpobh_pharrfnd_dt.

    SELECT * FROM zpobh_ot_dt INTO TABLE @DATA(lt_zpobh_ot_dt).
    DELETE zpobh_ot_dt FROM TABLE @lt_zpobh_ot_dt.

    " Recreate table """"""""""""""""""""""""""""""""""""""""""""""""""""

    SELECT * FROM zipd_postingbill INTO TABLE @DATA(lt_pobillhdr).
    SORT lt_pobillhdr BY patient_id ipd_bill.
*  select * from zbill_head_item INTO table @data(lt_pobillhead).
    DATA lv_ipdbill_i TYPE i.
    lv_ipdbill_i = 5000000.
    DATA lv_ipdbill TYPE zipd_fbill_hdr-ipd_bill.
*    lv_ipdbill =
    DELETE zipd_postingbill FROM TABLE @lt_pobillhdr.
    LOOP AT lt_pobillhdr ASSIGNING FIELD-SYMBOL(<ls_pobillhdr>).
      SELECT * FROM zbill_head_item
      WHERE patient_id = @<ls_pobillhdr>-patient_id
      AND ipd_bill = @<ls_pobillhdr>-ipd_bill
      INTO TABLE @DATA(lt_pobillhead).
      DELETE zbill_head_item FROM TABLE @lt_pobillhead.
      " Correcting IPD Bill.
      <ls_pobillhdr>-ipd_bill = 'IP' && lv_ipdbill_i.
      LOOP AT lt_pobillhead ASSIGNING FIELD-SYMBOL(<ls_pobillhead>).
        <ls_pobillhead>-ipd_bill = <ls_pobillhdr>-ipd_bill.
        <ls_pobillhead>-patient_id = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zbill_head_item FROM TABLE @lt_pobillhead.

      SELECT * FROM zpobh_bed
        WHERE patientid = @<ls_pobillhdr>-patient_id
        AND ipdbill = @<ls_pobillhdr>-ipd_bill
        INTO TABLE @DATA(lt_pobh_bed).
      DELETE zpobh_bed FROM TABLE @lt_pobh_bed.
      " Correcting Bed.
      LOOP AT lt_pobh_bed ASSIGNING FIELD-SYMBOL(<ls_pobh_bed>).
        <ls_pobh_bed>-ipdbill = <ls_pobillhdr>-ipd_bill.
        <ls_pobh_bed>-patientid = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zpobh_bed FROM TABLE @lt_pobh_bed.
      SELECT * FROM zpobh_doc
        WHERE patientid = @<ls_pobillhdr>-patient_id
        AND ipdbill = @<ls_pobillhdr>-ipd_bill
        INTO TABLE @DATA(lt_pobh_doc).
      DELETE zpobh_doc FROM TABLE @lt_pobh_doc.
      " Correcting Doc.
      LOOP AT lt_pobh_doc ASSIGNING FIELD-SYMBOL(<ls_pobh_doc>).
        <ls_pobh_doc>-ipdbill = <ls_pobillhdr>-ipd_bill.
        <ls_pobh_doc>-patientid = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zpobh_doc FROM TABLE @lt_pobh_doc.
      SELECT * FROM zpobh_spr
        WHERE patientid = @<ls_pobillhdr>-patient_id
        AND ipdbill = @<ls_pobillhdr>-ipd_bill
        INTO TABLE @DATA(lt_pobh_spr).
      DELETE zpobh_spr FROM TABLE @lt_pobh_spr.
      " Correcting Spr.
      LOOP AT lt_pobh_spr ASSIGNING FIELD-SYMBOL(<ls_pobh_spr>).
        <ls_pobh_spr>-ipdbill = <ls_pobillhdr>-ipd_bill.
        <ls_pobh_spr>-patientid = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zpobh_spr FROM TABLE @lt_pobh_spr.

      SELECT * FROM zpobh_pharma
        WHERE patientid = @<ls_pobillhdr>-patient_id
        AND ipdbill = @<ls_pobillhdr>-ipd_bill
        INTO TABLE @DATA(lt_pobh_pharma).
      DELETE zpobh_pharma FROM TABLE @lt_pobh_pharma.
      " Correcting Pharma.
      LOOP AT lt_pobh_pharma ASSIGNING FIELD-SYMBOL(<ls_pobh_pharma>).
        <ls_pobh_pharma>-ipdbill = <ls_pobillhdr>-ipd_bill.
        <ls_pobh_pharma>-patientid = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zpobh_pharma FROM TABLE @lt_pobh_pharma.
      SELECT * FROM zpobh_pharrfnd
        WHERE patientid = @<ls_pobillhdr>-patient_id
        AND ipdbill = @<ls_pobillhdr>-ipd_bill
        INTO TABLE @DATA(lt_pobh_pharrfnd).
      DELETE zpobh_pharrfnd FROM TABLE @lt_pobh_pharrfnd.
      " Correcting Phar rfnd.
      LOOP AT lt_pobh_pharrfnd ASSIGNING FIELD-SYMBOL(<ls_pobh_pharrfnd>).
        <ls_pobh_pharrfnd>-ipdbill = <ls_pobillhdr>-ipd_bill.
        <ls_pobh_pharrfnd>-patientid = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zpobh_pharrfnd FROM TABLE @lt_pobh_pharrfnd.
      SELECT * FROM zpobh_ot
        WHERE patientid = @<ls_pobillhdr>-patient_id
        AND ipdbill = @<ls_pobillhdr>-ipd_bill
        INTO TABLE @DATA(lt_pobh_ot).
      DELETE zpobh_ot FROM TABLE @lt_pobh_ot.
      " Correcting Phar rfnd.
      LOOP AT lt_pobh_ot ASSIGNING FIELD-SYMBOL(<ls_pobh_ot>).
        <ls_pobh_ot>-ipdbill = <ls_pobillhdr>-ipd_bill.
        <ls_pobh_ot>-patientid = <ls_pobillhdr>-patient_id.
      ENDLOOP.
      MODIFY zpobh_ot FROM TABLE @lt_pobh_ot.
      lv_ipdbill_i += 1 .
    ENDLOOP.
    MODIFY zipd_postingbill FROM TABLE @lt_pobillhdr.
    out->write( 'Done...' ).
  ENDMETHOD.
ENDCLASS.

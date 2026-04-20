CLASS zcl_finalbill_key_adjust DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FINALBILL_KEY_ADJUST IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    TYPES: BEGIN OF ty_temp,
             patientid TYPE zpatient_id,
             ipdbill   TYPE zipd_bill,
           END OF ty_temp.
    DATA: lt_temp TYPE TABLE OF ty_temp.

    SELECT * FROM zipd_fbill_hdr
    INTO TABLE @DATA(lt_ipd_bill).
    SELECT * FROM zbill_head_item
    INTO TABLE @DATA(lt_ipd_billhead).
    SELECT * FROM zpatbh_bed
    INTO TABLE @DATA(lt_zpatbh_bed).
    SELECT * FROM zpatbh_doc
    INTO TABLE @DATA(lt_zpatbh_doc).
    SELECT * FROM zpatbh_spr
    INTO TABLE @DATA(lt_zpatbh_spr).
    SELECT * FROM zpatbh_pharma
    INTO TABLE @DATA(lt_zpatbh_pharma).
    SELECT * FROM zpatbh_pharrfnd
    INTO TABLE @DATA(lt_zpatbh_pharrfnd).
    SELECT * FROM zpatbh_ot
    INTO TABLE @DATA(lt_zpatbh_ot).
    SELECT * FROM zpatbh_exclude
    INTO TABLE @DATA(lt_zpatbh_exclude).
    SORT : lt_ipd_bill BY patient_id,
           lt_ipd_billhead BY patient_id,
           lt_zpatbh_bed BY patientid,
           lt_zpatbh_doc BY patientid,
           lt_zpatbh_spr BY patientid,
           lt_zpatbh_pharma BY patientid,
           lt_zpatbh_pharrfnd BY patientid,
           lt_zpatbh_ot BY patientid,
           lt_zpatbh_exclude BY patientid.
    DATA(lt_ipd_bill_old) = lt_ipd_bill.
    DATA(lt_z_old) = lt_ipd_bill.
    DATA(lt_ipd_billhead_old) = lt_ipd_billhead.
    DATA(lt_zpatbh_bed_old) = lt_zpatbh_bed.
    DATA(lt_zpatbh_doc_old) = lt_zpatbh_doc.
    DATA(lt_zpatbh_spr_old) = lt_zpatbh_spr.
    DATA(lt_zpatbh_pharma_old) = lt_zpatbh_pharma.
    DATA(lt_zpatbh_pharrfnd_old) = lt_zpatbh_pharrfnd.
    DATA(lt_zpatbh_ot_old) = lt_zpatbh_ot.
    DATA(lt_zpatbh_exclude_old) = lt_zpatbh_exclude.

    lt_temp = CORRESPONDING #( lt_ipd_bill MAPPING ipdbill = ipd_bill patientid = patient_id ).
    SORT lt_temp BY patientid.
    DELETE ADJACENT DUPLICATES FROM lt_temp COMPARING patientid.
    DELETE lt_temp WHERE ipdbill IS INITIAL.

    DATA(lv_prefix) = 'IP'.
    DATA(lv_initial) = 'IP5000000'.
    DATA lv_suffix TYPE c LENGTH 7.
    DATA(num_ipd_bill) = CONV i( lv_initial+2(7) ).

    LOOP AT lt_temp ASSIGNING FIELD-SYMBOL(<ls_temp>).
      num_ipd_bill += 1.
      DATA(lv_ipd_bill) = |{ lv_prefix }{ num_ipd_bill }|.
      <ls_temp>-ipdbill = lv_ipd_bill.
    ENDLOOP.

    LOOP AT lt_ipd_bill ASSIGNING FIELD-SYMBOL(<ls_ipd_bill>).
      READ TABLE lt_temp INTO DATA(ls_temp) WITH KEY patientid = <ls_ipd_bill>-patient_id BINARY SEARCH.
      <ls_ipd_bill>-ipd_bill = ls_temp-ipdbill.
    ENDLOOP.
    " Bill Head
    LOOP AT lt_ipd_billhead ASSIGNING FIELD-SYMBOL(<ls_ipd_billhead>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_billhead>-patient_id BINARY SEARCH.
      <ls_ipd_billhead>-ipd_bill = ls_temp-ipdbill.
    ENDLOOP.
    " Bed
    LOOP AT lt_zpatbh_bed ASSIGNING FIELD-SYMBOL(<ls_ipd_bed>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_bed>-patientid BINARY SEARCH.
      <ls_ipd_bed>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    " doc
    LOOP AT lt_zpatbh_doc ASSIGNING FIELD-SYMBOL(<ls_ipd_doc>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_doc>-patientid BINARY SEARCH.
      <ls_ipd_doc>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    " SPR
    LOOP AT lt_zpatbh_spr ASSIGNING FIELD-SYMBOL(<ls_ipd_spr>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_spr>-patientid BINARY SEARCH.
      <ls_ipd_spr>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    " pharma
    LOOP AT lt_zpatbh_pharma ASSIGNING FIELD-SYMBOL(<ls_ipd_pharma>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_pharma>-patientid BINARY SEARCH.
      <ls_ipd_pharma>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    " pharrfnd
    LOOP AT lt_zpatbh_pharrfnd ASSIGNING FIELD-SYMBOL(<ls_ipd_pharrfnd>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_pharrfnd>-patientid BINARY SEARCH.
      <ls_ipd_pharrfnd>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    " OT
    LOOP AT lt_zpatbh_ot ASSIGNING FIELD-SYMBOL(<ls_ipd_ot>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_ot>-patientid BINARY SEARCH.
      <ls_ipd_ot>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    " Exclude
    LOOP AT lt_zpatbh_exclude ASSIGNING FIELD-SYMBOL(<ls_ipd_exclude>).
      CLEAR: ls_temp.
      READ TABLE lt_temp INTO ls_temp WITH KEY patientid = <ls_ipd_exclude>-patientid BINARY SEARCH.
      <ls_ipd_exclude>-ipdbill = ls_temp-ipdbill.
    ENDLOOP.
    DELETE lt_zpatbh_bed WHERE patientid IS INITIAL.
    DELETE lt_zpatbh_doc WHERE patientid IS INITIAL.
    DELETE lt_zpatbh_spr WHERE patientid IS INITIAL.
    DELETE lt_zpatbh_pharma WHERE patientid IS INITIAL.
    DELETE lt_zpatbh_pharrfnd WHERE patientid IS INITIAL.
    DELETE lt_zpatbh_ot WHERE patientid IS INITIAL.
    DELETE lt_zpatbh_exclude WHERE patientid IS INITIAL.
    DELETE lt_ipd_billhead WHERE patient_id IS INITIAL.
    DELETE lt_ipd_bill WHERE patient_id IS INITIAL.

    DELETE zipd_fbill_hdr  FROM TABLE @lt_ipd_bill_old.
    DELETE zbill_head_item FROM TABLE @lt_ipd_billhead_old.
    DELETE zpatbh_bed      FROM TABLE @lt_zpatbh_bed_old.
    DELETE zpatbh_doc      FROM TABLE @lt_zpatbh_doc_old.
    DELETE zpatbh_spr      FROM TABLE @lt_zpatbh_spr_old.
    DELETE zpatbh_pharma   FROM TABLE @lt_zpatbh_pharma_old.
    DELETE zpatbh_pharrfnd FROM TABLE @lt_zpatbh_pharrfnd_old.
    DELETE zpatbh_ot       FROM TABLE @lt_zpatbh_ot_old.
    DELETE zpatbh_exclude  FROM TABLE @lt_zpatbh_exclude_old.

    MODIFY zipd_fbill_hdr  FROM TABLE @lt_ipd_bill.
    MODIFY zbill_head_item FROM TABLE @lt_ipd_billhead.
    MODIFY zpatbh_bed      FROM TABLE @lt_zpatbh_bed.
    MODIFY zpatbh_doc      FROM TABLE @lt_zpatbh_doc.
    MODIFY zpatbh_spr      FROM TABLE @lt_zpatbh_spr.
    MODIFY zpatbh_pharma   FROM TABLE @lt_zpatbh_pharma.
    MODIFY zpatbh_pharrfnd FROM TABLE @lt_zpatbh_pharrfnd.
    MODIFY zpatbh_ot       FROM TABLE @lt_zpatbh_ot.
    MODIFY zpatbh_exclude  FROM TABLE @lt_zpatbh_exclude.

    COMMIT WORK.
    out->write( |Done...| ).
  ENDMETHOD.
ENDCLASS.

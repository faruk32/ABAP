CLASS zcl_lt_exclude_date DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_LT_EXCLUDE_DATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    TYPES: BEGIN OF ty_billhead,
             patient_id  TYPE zipd_fbill_hdr-patient_id,
             ipd_bill    TYPE zipd_fbill_hdr-ipd_bill,
             itm_no      TYPE zbill_head_item-itm_no,
             matnr       TYPE matnr,
             MATgrp      TYPE zmat_group,
             service     TYPE zsarvice_pack,
             date        TYPE zdate,
             billhead    TYPE zfinalbillhead-billhead,
             subbillhead TYPE zfinalbillhead-subbillhead,
             rate        TYPE  zamount,
             cuky        TYPE  zbill_head_item-cuky,
           END OF ty_billhead.
    TYPES: tt_billhead TYPE TABLE OF ty_billhead.
    TYPES: BEGIN OF ty_collected_billhead,
             patient_id  TYPE zipd_fbill_hdr-patient_id,
             ipd_bill    TYPE zipd_fbill_hdr-ipd_bill,
             itm_no      TYPE zbill_head_item-itm_no,
             billhead    TYPE zfinalbillhead-billhead,
             subbillhead TYPE zfinalbillhead-subbillhead,
             rate        TYPE  zamount,
             cuky        TYPE  zbill_head_item-cuky,
           END OF ty_collected_billhead.
    TYPES: tt_billheadcollected TYPE TABLE OF ty_collected_billhead.
    DATA: lv_adm_dt TYPE zdate,
          lv_end_dt TYPE zdate,
          low_date  TYPE zdate,
          high_date TYPE zdate.
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).
    DATA(today) = cl_abap_context_info=>get_system_date( ).
    lv_adm_dt = '20250202'.  " Admission Date // 20250101
    lv_end_dt = '20250204'.  " Discharge Date //
    low_date = '20250202'.   " Valid From //
    high_date = '20250204'.  " valid to

    DATA(lt_dates) = lo_billhead->collectdate(
          adm_date = lv_adm_dt
          discharge_date = lv_end_dt
          low_date = low_date
          high_date = high_date
                  ).
    out->write( lt_dates ).
    out->write( 'Done...' ).

  ENDMETHOD.
ENDCLASS.

CLASS zcl_doctor_accounting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_zdoc_fees_item,
             client          TYPE  mandt,
             uuid            TYPE  uuid,
             slno            TYPE  zslno,
             accodate        TYPE  zdate,
             doctorname      TYPE  zdocname,
             doctorid        TYPE  zdoctoruid,
             doctordept      TYPE  c LENGTH 40,
             payername       TYPE  c LENGTH 120,
             payercat        TYPE  zpayer_cat,
             payerid         TYPE  zpayer,
             patientid       TYPE  zpatient_id,
             patientname     TYPE c LENGTH 120,
             billno          TYPE  zadm_id,
             admid           TYPE  zadm_id,
             admdate         TYPE  zeff_date,
             disdate         TYPE  zeff_date,
             cukyfield       TYPE  c LENGTH 3,
             billcharge      TYPE  zamount,
             unit_field      TYPE  c LENGTH 2,
             docqty          TYPE  zquanty,
             servicetype     TYPE  c LENGTH 3,
             opdprocedure    TYPE  zsurgery,
             ipdprocedure    TYPE  zsurgery,
             roleplay        TYPE  zrole_play,
             roleplayqty     TYPE  zquanty,
             roleplayamt     TYPE  zamount,
             referral        TYPE  zamount,
             grossamt        TYPE  zgross_amt,
             tds             TYPE  zamount,
             netamt          TYPE  zamount,
             packageamt      TYPE  zamount,
             device          TYPE  zamount,
             implant         TYPE  zamount,
             implantballon   TYPE  zamount,
             zcreatedby      TYPE  abp_creation_user,
             zcreatedat      TYPE  abp_creation_tstmpl,
             zchangedby      TYPE  abp_locinst_lastchange_user,
             zlcllastchanged TYPE  abp_locinst_lastchange_tstmpl,
             zlastchanged    TYPE  abp_lastchange_tstmpl,
           END OF ty_zdoc_fees_item,
           ty_doc TYPE STANDARD TABLE OF ty_zdoc_fees_item WITH EMPTY KEY.

    CLASS-METHODS: doc_account_handler
      IMPORTING
                fromdate              TYPE zdate
                todate                TYPE zdate
      RETURNING VALUE(doc_accounting) TYPE ty_doc.
    TYPES: BEGIN OF ty_zdoc_fees_items,
             client          TYPE mandt,
             uuid            TYPE uuid,
             slno            TYPE zslno,
             accodate        TYPE zdate,
             doctorname      TYPE zdocname,
             doctorid        TYPE zdoctoruid,
             doctordept      TYPE c LENGTH 40,
             payername       TYPE c LENGTH 120,
             payercat        TYPE zpayer_cat,
             payerid         TYPE zpayer,
             patientid       TYPE zpatient_id,
             patientname     TYPE c LENGTH 120,
             billno          TYPE zadm_id,
             admid           TYPE zadm_id,
             admdate         TYPE zeff_date,
             disdate         TYPE zeff_date,
             cukyfield       TYPE c LENGTH 3,
             billcharge      TYPE zamount,
             unit_field      TYPE c LENGTH 2,
             docqty          TYPE zquanty,
             servicetype     TYPE c LENGTH 3,
             opdprocedure    TYPE zsurgery,
             ipdprocedure    TYPE zsurgery,
             roleplay        TYPE zrole_play,
             roleplayqty     TYPE zquanty,
             roleplayamt     TYPE zamount,
             referral        TYPE zamount,
             grossamt        TYPE zgross_amt,
             tds             TYPE zamount,
             netamt          TYPE zamount,
             packageamt      TYPE zamount,
             device          TYPE zamount,
             implant         TYPE zamount,
             implantballon   TYPE zamount,
             zcreatedby      TYPE abp_creation_user,
             zcreatedat      TYPE abp_creation_tstmpl,
             zchangedby      TYPE abp_locinst_lastchange_user,
             zlcllastchanged TYPE abp_locinst_lastchange_tstmpl,
             zlastchanged    TYPE abp_lastchange_tstmpl,
           END OF ty_zdoc_fees_items.

    TYPES ty_docs TYPE STANDARD TABLE OF ty_zdoc_fees_items WITH EMPTY KEY.

    CLASS-METHODS: doc_account_handler1
      IMPORTING
        fromdate              TYPE zdate
        todate                TYPE zdate
      RETURNING
        VALUE(doc_accounting) TYPE ty_doc.

    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
    " --- Helper Types for IPD Logic ---
    TYPES: BEGIN OF ty_package_map,
             adm_id         TYPE zadm_id,
             admpack        TYPE char90,
             validfrom      TYPE dats,
             validto        TYPE dats,
             is_surgery_pkg TYPE abap_bool,
           END OF ty_package_map.
    TYPES: tt_package_map   TYPE STANDARD TABLE OF ty_package_map WITH EMPTY KEY.

    TYPES: tt_excl_billhead TYPE STANDARD TABLE OF zipd_adm_pack_dt WITH EMPTY KEY.
    TYPES: tt_excl_subhead  TYPE STANDARD TABLE OF zipd_adm_bill_sh WITH EMPTY KEY.

    " --- Processing Methods ---
    CLASS-METHODS: process_opd
      IMPORTING fromdate       TYPE zdate
                todate         TYPE zdate
      CHANGING  doc_accounting TYPE ty_doc.

    CLASS-METHODS: process_ipd
      IMPORTING fromdate       TYPE zdate
                todate         TYPE zdate
      CHANGING  doc_accounting TYPE ty_doc.
    CLASS-METHODS: get_visit_percentage
      IMPORTING iv_doctorid    TYPE zdoctoruid
                iv_payer       TYPE zopd_bill-payer
                iv_payerid     TYPE zadm_id
                iv_typecase    TYPE zadm_status
                iv_dept        TYPE string
                iv_is_ipd      TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_perc) TYPE zdocpercentage.
    " --- Calculation Helpers ---
*    CLASS-METHODS: get_doctor_share_perc
*      IMPORTING iv_doctorid    TYPE zdoctoruid
*                iv_payer       TYPE zopd_bill-payer
*                iv_payerid     TYPE zadm_id
*                iv_typecase    TYPE zadm_status
*                iv_dept        TYPE string
*                iv_is_ipd      TYPE abap_bool DEFAULT abap_false
*      RETURNING VALUE(rv_perc) TYPE zdocpercentage.

    CLASS-METHODS: get_doctor_share_fixed
      IMPORTING iv_doctorid   TYPE zdoctoruid
                iv_payer      TYPE zopd_bill-payer
                iv_payerid    TYPE zadm_id
                iv_typecase   TYPE zadm_status
                iv_dept       TYPE string
                iv_is_ipd     TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_amt) TYPE zamount.
    CLASS-METHODS: get_surgery_share
      IMPORTING iv_doctorid         TYPE zdoctoruid
                iv_payer            TYPE zopd_bill-payer
                iv_payerid          TYPE zadm_id
                iv_typecase         TYPE zadm_status
                iv_surgtype         TYPE ztypeofipd
                iv_role             TYPE zrplay
                iv_base_amt         TYPE zamount
      RETURNING VALUE(rv_final_amt) TYPE zamount.
ENDCLASS.



CLASS ZCL_DOCTOR_ACCOUNTING IMPLEMENTATION.


  METHOD doc_account_handler.
    TYPES: BEGIN OF opd_servicepack,
             payer       TYPE zpayer,
             payeruhid   TYPE zpatient_id,
             payername   TYPE c LENGTH 120,
             opbill      TYPE zadm_id,
             patientid   TYPE zadm_id,
             patientname TYPE c LENGTH 120,
             typeofcase  TYPE zadm_status,
             billdate    TYPE zdate,
             matnr       TYPE matnr,
             matdes      TYPE maktx,
             dept        TYPE ztypeofopd,
             docfee_appl TYPE abap_boolean,
             doctorname  TYPE zdoctorname,
             doctorid    TYPE zdoctoruid,
             amount      TYPE zamount,
           END OF opd_servicepack,

           BEGIN OF ipd_surg_pack,

             admid           TYPE zadm_id,
             patientid       TYPE zadm_id,
             patientname     TYPE c LENGTH 120,
             typeofcase      TYPE zadm_status,
             payer           TYPE zpayer,
             payeruhid       TYPE zpatient_id,
             payername       TYPE c LENGTH 120,
             surgdate        TYPE zdate,
             surgname        TYPE c LENGTH 120,
             surgtype        TYPE ztypeofipd,
             surgrole        TYPE zrole_play,
             doctorname      TYPE zdoctorname,
             doctordept      TYPE c LENGTH 40,
             doctorid        TYPE zdoctoruid,
             packageamount   TYPE zamount,
             surgroleplayamt TYPE zamount,
           END OF ipd_surg_pack,
           BEGIN OF ty_implant,
             admid         TYPE zadm_id,
             patientid     TYPE zadm_id,
             implantamount TYPE zamount,
           END OF ty_implant.
    DATA: it_opd_serpack TYPE STANDARD TABLE OF opd_servicepack,
          wa_opd_serpack TYPE opd_servicepack.
    DATA: it_ipd_serpack TYPE STANDARD TABLE OF ipd_surg_pack,
          wa_ipd_serpack TYPE ipd_surg_pack.
    DATA: it_imp TYPE STANDARD TABLE OF ty_implant,
          wa_imp TYPE ty_implant.

    TYPES: ot_mtart    TYPE zmat_code,
           lr_ot_mtart TYPE RANGE OF ot_mtart.
    DATA: lt_ot_mtart TYPE lr_ot_mtart.

    lt_ot_mtart = VALUE lr_ot_mtart(
                                        LET s = 'I'
                                            o = 'EQ'
                                        IN sign   = s
                                           option = o
                                           ( low = '' )
                                           ( low = 'ZEQUIP' )
                                           ( low = 'ZLASER' )
                                           ( low = 'ZMEDICINE' )
                                           ( low = 'ZOPER' )
                                           ( low = 'ZOTHSPECI' )
                                           ( low = 'ZSPECICON' )
                                           ( low = 'ZSUNDRIES' )
                                           ( low = 'ZSURGEON' )
                                           ( low = 'ZTHEATRE' )
                                           ( low = 'ZANA GAS' )
                                           ( low = 'ZANATHES' )
                                           ( low = 'ZASSIST' )
                                           ( low = 'ZIMPLANT' )

                                          ).
    DATA : lt_ipdadm_billhead_final    TYPE STANDARD TABLE OF zipd_adm_pack_dt, " Final bill head for decidng create or update
           lt_ipdadm_subbillhead_final TYPE STANDARD TABLE OF zipd_adm_bill_sh, " Final Sub Bill Head for decidng create or update
           lt_ipdadm_service_final     TYPE STANDARD TABLE OF zipd_adm_pck_srv, " Final Service Head for decidng create or update
           lt_ipdadm_billhead          TYPE STANDARD TABLE OF zipd_adm_pack_dt, " Final bill head for decidng create or update
           lt_ipdadm_subbillhead       TYPE STANDARD TABLE OF zipd_adm_bill_sh, " Final Sub Bill Head for decidng create or update
           lt_ipdadm_service           TYPE STANDARD TABLE OF zipd_adm_pck_srv. " Final Service Head for decidng create or update

    DATA(today) = cl_abap_context_info=>get_system_date( ).
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).

    TYPES: BEGIN OF ty_billhd,
             ipd_pack     TYPE  zipd_pack,
             bill_head    TYPE zbill_head,
             bill_subhead TYPE zbill_head,
           END OF ty_billhd.
    DATA: pro_bill_head    TYPE TABLE OF ty_billhd,
          wa_pro_bill_head TYPE ty_billhd.

    DATA: lt_opd_packmat      TYPE STANDARD TABLE OF zopd_pack_hd,
          lt_adm_id           TYPE STANDARD TABLE OF zipd_disward,
          lt_opd_bill         TYPE STANDARD TABLE OF zopd_bill,
          final_opd_serpack   TYPE STANDARD TABLE OF zservices,
          final_ipd_sprid     TYPE STANDARD TABLE OF zipd_spr,
          final_ipd_doctor    TYPE STANDARD TABLE OF zipd_doc_item,
          lt_ipd_doctor       TYPE STANDARD TABLE OF zipd_doc_item,
          final_ipd_admrole   TYPE STANDARD TABLE OF zipd_adm_role,
          final_ipd_admpackhd TYPE STANDARD TABLE OF zipd_adm_pack_hd,
          final_spr_item      TYPE STANDARD TABLE OF zipd_spr_item,
          final_adm           TYPE STANDARD TABLE OF zipd_adm,
          final_surg_hdr      TYPE STANDARD TABLE OF zipd_surg_hdr,
          final_surg_role     TYPE STANDARD TABLE OF zipd_surg_role_i,
          it_opd_ser          TYPE STANDARD TABLE OF zopd_bill,
          ls_final            TYPE ty_zdoc_fees_item.

************************************************************OPD*****************************************************************
    SELECT * FROM zclinic_book WHERE book_date GE @fromdate AND book_date LE @todate AND refundstatus  IS INITIAL INTO TABLE @DATA(lt_clinic_book). "OPD clinic booking
    SELECT * FROM zservices WHERE book_dt GE @fromdate AND book_dt LE @todate AND refundstatus  IS INITIAL INTO TABLE @DATA(lt_opd_service). "OPD Service

    SELECT * FROM zopd_pack_hd INTO TABLE @lt_opd_packmat. "OPD PACKAGE
    LOOP AT lt_opd_service INTO DATA(ls_opd_service).
      LOOP AT lt_opd_packmat INTO DATA(ls_opdpack) WHERE material = ls_opd_service-sermatnr.
        SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @ls_opd_service-opd_id INTO @DATA(wa_opdserhd).
        IF wa_opdserhd-typeofcase = 'Private'.
          wa_opd_serpack-typeofcase = wa_opdserhd-typeofcase.
          wa_opd_serpack-payer       = wa_opdserhd-payer .
          wa_opd_serpack-payeruhid   = wa_opdserhd-payeruhid .
          wa_opd_serpack-payername   = wa_opdserhd-payername .
          wa_opd_serpack-opbill      = wa_opdserhd-opd_bill .
          wa_opd_serpack-patientname = wa_opdserhd-pat_name.
          wa_opd_serpack-patientid   = wa_opdserhd-patient_id.
          wa_opd_serpack-billdate    = wa_opdserhd-zdate .
          wa_opd_serpack-matnr       = ls_opdpack-material.
          wa_opd_serpack-matdes      = ls_opdpack-materialdes.
          wa_opd_serpack-dept        = 'REF'.
          wa_opd_serpack-docfee_appl = ls_opdpack-docfee_appl.
*          wa_opd_serpack-doctorid    = ls_opd_service-doctorid.
          IF wa_opdserhd-ext_doctor IS INITIAL AND wa_opdserhd-int_doctor IS NOT INITIAL.
            wa_opd_serpack-doctorname  = wa_opdserhd-int_doctor.
            SELECT SINGLE doctorid FROM zvh_ext_doc WHERE doctorname = @wa_opdserhd-int_doctor INTO @wa_opd_serpack-doctorid.
          ELSEIF wa_opdserhd-ext_doctor IS NOT INITIAL AND wa_opdserhd-int_doctor IS INITIAL.
            wa_opd_serpack-doctorname  = wa_opdserhd-ext_doctor.
            SELECT SINGLE doctorid FROM zvh_hospital_doc WHERE doctorname = @wa_opdserhd-ext_doctor INTO @wa_opd_serpack-doctorid.
          ENDIF.
          wa_opd_serpack-amount      = ls_opd_service-amount.

          APPEND wa_opd_serpack TO it_opd_serpack.
        ELSEIF wa_opdserhd-typeofcase = 'PRIVATE'.
          wa_opd_serpack-typeofcase = wa_opdserhd-typeofcase.
          wa_opd_serpack-payer       = wa_opdserhd-payer .
          wa_opd_serpack-payeruhid   = wa_opdserhd-payeruhid .
          wa_opd_serpack-payername   = wa_opdserhd-payername .
          wa_opd_serpack-opbill      = wa_opdserhd-opd_bill .
          wa_opd_serpack-patientname = wa_opdserhd-pat_name.
          wa_opd_serpack-patientid   = wa_opdserhd-patient_id.
          wa_opd_serpack-billdate    = wa_opdserhd-zdate .
          wa_opd_serpack-matnr       = ls_opdpack-material.
          wa_opd_serpack-matdes      = ls_opdpack-materialdes.
          wa_opd_serpack-dept        = ls_opdpack-department.
          wa_opd_serpack-docfee_appl = ls_opdpack-docfee_appl.
          wa_opd_serpack-doctorid    = ls_opd_service-doctorid.
          wa_opd_serpack-doctorname  = ls_opd_service-doctorname.
          wa_opd_serpack-amount      = ls_opd_service-amount.

          APPEND wa_opd_serpack TO it_opd_serpack.
        ELSE.
          wa_opd_serpack-typeofcase = wa_opdserhd-typeofcase.
          wa_opd_serpack-payer       = wa_opdserhd-payer .
          wa_opd_serpack-payeruhid   = wa_opdserhd-payeruhid .
          wa_opd_serpack-payername   = wa_opdserhd-payername .
          wa_opd_serpack-opbill      = wa_opdserhd-opd_bill .
          wa_opd_serpack-patientname = wa_opdserhd-pat_name.
          wa_opd_serpack-patientid   = wa_opdserhd-patient_id.
          wa_opd_serpack-billdate    = wa_opdserhd-zdate .
          wa_opd_serpack-matnr       = ls_opdpack-material.
          wa_opd_serpack-matdes      = ls_opdpack-materialdes.
          wa_opd_serpack-dept        = ls_opdpack-department.
          wa_opd_serpack-docfee_appl = ls_opdpack-docfee_appl.
          wa_opd_serpack-doctorid    = ls_opd_service-doctorid.
          wa_opd_serpack-doctorname  = ls_opd_service-doctorname.
          wa_opd_serpack-amount      = ls_opd_service-amount.

          APPEND wa_opd_serpack TO it_opd_serpack.
        ENDIF.
        CLEAR: wa_opd_serpack , ls_opdpack .
      ENDLOOP.
      CLEAR: ls_opd_service.
      IF ls_opd_service-sermatnr = '140002056'.
        wa_opd_serpack-typeofcase = wa_opdserhd-typeofcase.
        wa_opd_serpack-payer       = wa_opdserhd-payer .
        wa_opd_serpack-payeruhid   = wa_opdserhd-payeruhid .
        wa_opd_serpack-payername   = wa_opdserhd-payername .
        wa_opd_serpack-opbill      = wa_opdserhd-opd_bill .
        wa_opd_serpack-patientname = wa_opdserhd-pat_name.
        wa_opd_serpack-patientid   = wa_opdserhd-patient_id.
        wa_opd_serpack-billdate    = wa_opdserhd-zdate .
        wa_opd_serpack-matnr       = ls_opd_service-sermatnr.
        wa_opd_serpack-matdes      = ls_opd_service-ser_pack.
        wa_opd_serpack-dept        = 'PHYSIO'.
*          wa_opd_serpack-docfee_appl = ls_opdpack-docfee_appl.
        wa_opd_serpack-doctorid    = ls_opd_service-doctorid.
        wa_opd_serpack-doctorname  = ls_opd_service-doctorname.
        wa_opd_serpack-amount      = ls_opd_service-amount.
      ENDIF.
    ENDLOOP.
*************************************************************IPD*******************************************************************************

    SELECT * FROM zipd_disward WHERE zdate LE @todate AND zdate GE @fromdate INTO TABLE @lt_adm_id. " IPD Discharge Ward
    LOOP AT lt_adm_id INTO DATA(ls_admid).

      SELECT SINGLE * FROM zipd_spr_item    WHERE adm_id = @ls_admid-admissionid  INTO  @DATA(lt_spr_item).
      SELECT SINGLE * FROM zipd_adm         WHERE adm_id = @ls_admid-admissionid  INTO  @DATA(lt_adm).
      SELECT  * FROM zipd_spr_item WHERE adm_id = @ls_admid-admissionid AND patientid = @ls_admid-patientid AND matgrp = 'ZIMPLANT' AND cancle NE 'CANCEL' AND display IS INITIAL
                                            INTO TABLE @DATA(it_implant).
      LOOP AT it_implant INTO DATA(wa_implant).
        wa_imp-admid = wa_implant-adm_id.
        wa_imp-patientid = wa_implant-patientid.
        wa_imp-implantamount += ( wa_implant-charge * wa_implant-zqty ).
      ENDLOOP.
      APPEND wa_imp TO it_imp.
      APPEND lt_spr_item  TO final_spr_item       .
      APPEND lt_adm  TO final_adm            .
      CLEAR: wa_implant,
             wa_imp,
             lt_spr_item      ,
             lt_adm           .
    ENDLOOP.

    LOOP AT final_adm INTO DATA(ls_adm).
      SELECT  * FROM zipd_fbill_hdr WHERE adm_id = @ls_adm-adm_id INTO TABLE  @DATA(it_ipd_fbill_pdf).
      LOOP AT it_ipd_fbill_pdf ASSIGNING FIELD-SYMBOL(<fs_ipd_fbill_pdf>).
        SELECT * FROM zbill_head_item WHERE ipd_bill = @<fs_ipd_fbill_pdf>-ipd_bill INTO TABLE @DATA(it_ipd_fbill_i_pdf) .
        SELECT * FROM zipd_adm_pack_hd WHERE adm_id = @ls_adm-adm_id INTO TABLE @DATA(lt_ipdadm_pack_final).
        SELECT * FROM zipd_adm_pack_dt WHERE adm_id = @ls_adm-adm_id INTO TABLE @lt_ipdadm_billhead_final.
        SELECT * FROM zipd_adm_bill_sh WHERE adm_id = @ls_adm-adm_id INTO TABLE @lt_ipdadm_subbillhead_final.
        SELECT * FROM zipd_adm_pck_srv WHERE adm_id = @ls_adm-adm_id INTO TABLE @lt_ipdadm_service_final.
        IF lt_ipdadm_pack_final IS NOT INITIAL.

          IF lt_ipdadm_billhead_final IS NOT INITIAL.
            MOVE-CORRESPONDING lt_ipdadm_billhead_final TO pro_bill_head.
          ENDIF.

          LOOP AT it_ipd_fbill_i_pdf ASSIGNING FIELD-SYMBOL(<fs_fbill>).
            wa_pro_bill_head-ipd_pack     = <fs_fbill>-ipd_pack.
            wa_pro_bill_head-bill_head    = <fs_fbill>-bill_head.
            wa_pro_bill_head-bill_subhead = <fs_fbill>-bill_subhead.
            APPEND wa_pro_bill_head TO pro_bill_head.
            CLEAR: wa_pro_bill_head.
          ENDLOOP.

          DELETE pro_bill_head WHERE ipd_pack IS NOT INITIAL.

        ENDIF.
        SELECT SINGLE * FROM zpatient_reg WHERE customerid = @<fs_ipd_fbill_pdf>-patient_id INTO @DATA(wa_pat_reg).

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        "   Admission details:
        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @<fs_ipd_fbill_pdf>-adm_id
        AND patient_id = @<fs_ipd_fbill_pdf>-patient_id
        INTO @DATA(ls_admission).
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        "   Discharge details:
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        SELECT SINGLE * FROM zipd_discharge
        WHERE zadmissionid = @<fs_ipd_fbill_pdf>-adm_id
        AND zpatientid = @<fs_ipd_fbill_pdf>-patient_id
        INTO @DATA(ls_discharge).

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        "   Admission Package  details:
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA lv_adm_dt TYPE zipd_adm_pack_hd-validfrom.
        DATA lv_end_dt TYPE zipd_adm_pack_hd-validfrom.
        DATA: ls_bill_head TYPE zbill_head_item.

        lv_adm_dt =  ls_admission-eff_date .
        IF ls_discharge-zeffectdt IS NOT INITIAL.
          lv_end_dt = ls_discharge-zeffectdt .
        ELSE.
          lv_end_dt = today .
        ENDIF.

        DATA low_date TYPE zipd_adm_pack_hd-validfrom.
        DATA high_date TYPE zipd_adm_pack_hd-validfrom.

        IF low_date IS INITIAL.
          low_date = lv_end_dt.
        ENDIF.
        IF high_date IS INITIAL.
          high_date = lv_adm_dt.
        ENDIF.
******************** For Multiple package for same day or different**********
        IF lt_ipdadm_pack_final IS NOT INITIAL.
          SORT lt_ipdadm_pack_final BY validfrom.
          LOOP AT lt_ipdadm_pack_final INTO DATA(ls_header).

            IF  ls_header-validfrom LT low_date.
              low_date = ls_header-validfrom.
            ENDIF.
            IF  ls_header-validto GT high_date.
              high_date = ls_header-validto.
            ENDIF.


            DATA(lt_dates) = lo_billhead->collectdate(
              adm_date       = lv_adm_dt
              discharge_date = lv_end_dt
              low_date       = ls_header-validfrom
              high_date      = ls_header-validto
            ).
            DATA ls_date LIKE LINE OF lt_dates.
            TYPES: range TYPE RANGE OF datum.
            DATA: lt_date_range TYPE range,
                  wa_date_range TYPE LINE OF range.
            CLEAR: ls_date.
            LOOP AT lt_dates INTO ls_date.
              wa_date_range-sign = 'I'.
              wa_date_range-option = 'EQ'.
              wa_date_range-low = ls_date.
              APPEND wa_date_range TO lt_date_range.
              CLEAR: wa_date_range.
            ENDLOOP.

            SORT lt_date_range BY low.
            DELETE ADJACENT DUPLICATES FROM lt_date_range COMPARING low.


            DATA(lt_dates_exclude) = lo_billhead->excludedbillheaddate(
              adm_date       = ls_header-validfrom " low date = valid from date of package
              discharge_date = ls_header-validto " High date = valid to date of package
            ).

            DATA ls_ex_date LIKE LINE OF lt_dates_exclude.
            TYPES: ex_range TYPE RANGE OF datum.
            DATA: lt_ex_date_range      TYPE range,
                  lt_ex_date_range_temp TYPE range,
                  wa_ex_date_range      TYPE LINE OF range.
            LOOP AT lt_dates_exclude INTO ls_ex_date.
              wa_ex_date_range-sign = 'I'.
              wa_ex_date_range-option = 'EQ'.
              wa_ex_date_range-low = ls_ex_date.
              APPEND wa_ex_date_range TO lt_ex_date_range.
              CLEAR: wa_ex_date_range.
            ENDLOOP.
          ENDLOOP.
        ENDIF.
        MOVE-CORRESPONDING lt_ex_date_range TO lt_ex_date_range_temp.

        DATA: wa_bill_head TYPE zipd_adm_pack_dt,
              it_bill_head TYPE STANDARD TABLE OF zipd_adm_pack_dt.
        DATA: lt_billhead_date TYPE zcl_adm_pack_billhead_gen=>tt_date.
        DATA ls_billhead_date LIKE LINE OF lt_billhead_date.
        TYPES: billhead_date TYPE RANGE OF datum.
        DATA: it_billhead_date TYPE range,
              wa_billhead_date TYPE LINE OF range.
**********************************************************************
        IF lt_ipdadm_pack_final IS NOT INITIAL.
          IF lt_ipdadm_billhead_final IS NOT INITIAL.
            SORT lt_ipdadm_billhead_final BY bill_head.
            DELETE ADJACENT DUPLICATES FROM lt_ipdadm_billhead_final COMPARING bill_head.
            LOOP AT lt_ipdadm_billhead_final ASSIGNING FIELD-SYMBOL(<ipdadm_head>).

              SELECT  * FROM zipd_adm_pack_dt WHERE
              adm_id = @<ipdadm_head>-adm_id AND bill_head = @<ipdadm_head>-bill_head  INTO TABLE @it_bill_head.
              IF it_bill_head IS NOT INITIAL.
                LOOP AT it_bill_head INTO wa_bill_head.
                  SELECT SINGLE * FROM zipd_adm_pack_hd WHERE admpack = @wa_bill_head-admpack
                       AND adm_id = @wa_bill_head-adm_id   INTO @DATA(billhead_include_date).

                  lt_billhead_date = lo_billhead->excludedbillheaddate(
                    adm_date       = billhead_include_date-validfrom " low date = valid from date of package
                    discharge_date = billhead_include_date-validto " High date = valid to date of package
                  ).

                  CLEAR: it_billhead_date.
                  LOOP AT lt_billhead_date INTO ls_billhead_date.
                    wa_billhead_date-sign = 'I'.
                    wa_billhead_date-option = 'EQ'.
                    wa_billhead_date-low = ls_billhead_date.
                    APPEND wa_billhead_date TO it_billhead_date.
                    CLEAR: wa_billhead_date.
                  ENDLOOP.
                  DELETE ADJACENT DUPLICATES FROM it_billhead_date COMPARING ALL FIELDS.

                  IF <ipdadm_head>-bill_head = 'DOCTOR FEES'.
                    SELECT  * FROM zipd_doc_item WHERE adm_id = @<fs_ipd_fbill_pdf>-adm_id AND cancle NE 'CANCEL' AND display IS INITIAL AND sdate IN @it_billhead_date
                               INTO TABLE @lt_ipd_doctor.
                    APPEND LINES OF lt_ipd_doctor TO final_ipd_doctor.
                  ENDIF.

                  SELECT  * FROM zipd_doc_item WHERE adm_id = @<fs_ipd_fbill_pdf>-adm_id
                  AND cancle NE 'CANCEL'
                  AND display IS INITIAL
                  AND sdate NOT IN @it_billhead_date
                  INTO TABLE @lt_ipd_doctor.
                  APPEND LINES OF lt_ipd_doctor TO final_ipd_doctor.
                  IF <ipdadm_head>-bill_head = 'OPERATION CHARGES'.
                    SELECT * FROM zipd_surg_hdr    WHERE admid  = @<fs_ipd_fbill_pdf>-adm_id AND sydate IN @it_billhead_date   INTO TABLE  @DATA(lt_surg_hdr).
                    SELECT * FROM zipd_surg_role_i WHERE admid  = @<fs_ipd_fbill_pdf>-adm_id AND sydate IN @it_billhead_date AND cancel IS INITIAL  INTO TABLE  @DATA(lt_surg_role).
                    APPEND LINES OF lt_surg_hdr           TO final_surg_hdr       .
                    APPEND LINES OF lt_surg_role          TO final_surg_role      .
                    CLEAR : lt_surg_hdr, lt_surg_role.
                  ENDIF.
                  SELECT * FROM zipd_surg_hdr    WHERE admid  = @<fs_ipd_fbill_pdf>-adm_id AND sydate NOT IN @it_billhead_date   INTO TABLE  @lt_surg_hdr.
                  SELECT * FROM zipd_surg_role_i WHERE admid  = @<fs_ipd_fbill_pdf>-adm_id AND sydate NOT IN @it_billhead_date AND cancel IS INITIAL  INTO TABLE  @lt_surg_role.
                  APPEND LINES OF lt_surg_hdr           TO final_surg_hdr       .
                  APPEND LINES OF lt_surg_role          TO final_surg_role      .
                  CLEAR : lt_surg_hdr, lt_surg_role.

                  SELECT * FROM zipd_adm_role    WHERE adm_id = @<fs_ipd_fbill_pdf>-adm_id   INTO TABLE  @DATA(lt_ipd_admrole).       "IPD Admission Package Role
                  SELECT * FROM zipd_adm_pack_hd WHERE adm_id = @<fs_ipd_fbill_pdf>-adm_id  INTO TABLE  @DATA(lt_ipd_admpackhd).  "IPD Admission Package Header
                  APPEND LINES OF lt_ipd_admrole        TO final_ipd_admrole    .
                  APPEND LINES OF lt_ipd_admpackhd      TO final_ipd_admpackhd  .
                  CLEAR :  lt_ipd_admrole, lt_ipd_admpackhd.
                ENDLOOP.
              ENDIF.
            ENDLOOP.
          ENDIF.

        ELSE.  " Without Package
          CLEAR : lt_ipd_doctor.
          SELECT  * FROM zipd_doc_item WHERE adm_id = @<fs_ipd_fbill_pdf>-adm_id AND cancle NE 'CANCEL' AND display IS INITIAL "AND sdate IN @it_billhead_date
                               INTO TABLE @lt_ipd_doctor.
          MOVE-CORRESPONDING lt_ipd_doctor  TO final_ipd_doctor     .

          SELECT * FROM zipd_surg_hdr    WHERE admid  = @<fs_ipd_fbill_pdf>-adm_id  INTO TABLE  @lt_surg_hdr.
          SELECT * FROM zipd_surg_role_i WHERE admid  = @<fs_ipd_fbill_pdf>-adm_id  AND cancel IS INITIAL  INTO TABLE  @lt_surg_role.
          APPEND LINES OF lt_surg_hdr           TO final_surg_hdr       .
          APPEND LINES OF lt_surg_role          TO final_surg_role      .

        ENDIF.
      ENDLOOP.
    ENDLOOP.

    LOOP AT final_surg_hdr INTO DATA(ls_surg_hd).
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_surg_hd-admid INTO @DATA(ls_admpayer).
      LOOP AT final_surg_role INTO DATA(ls_surg_role) WHERE admid = ls_surg_hd-admid
                                                       AND sydate = ls_surg_hd-sydate
                                                       AND patientid = ls_surg_hd-patientid .

        wa_ipd_serpack-typeofcase       = ls_admpayer-adm_status.
        wa_ipd_serpack-admid            = ls_surg_hd-admid.
        wa_ipd_serpack-patientid        = ls_admpayer-patient_id.
        wa_ipd_serpack-patientname      = ls_admpayer-full_name.
        wa_ipd_serpack-payer            = ls_admpayer-payer.
        wa_ipd_serpack-payeruhid        = ls_admpayer-payerid.
        wa_ipd_serpack-payername        = ls_admpayer-payeruhid.
        wa_ipd_serpack-surgdate         = ls_surg_hd-sydate.
        wa_ipd_serpack-surgname         = ls_surg_hd-des.
        wa_ipd_serpack-surgtype         = ls_surg_hd-typeof.
        wa_ipd_serpack-surgrole         = ls_surg_role-rolepl.
        wa_ipd_serpack-doctorname       = ls_surg_role-hosdoc.
        IF ls_surg_role-doctorid IS NOT INITIAL.
          wa_ipd_serpack-doctorid         = ls_surg_role-doctorid.
        ELSE.
          SELECT SINGLE doctorid FROM zvh_ext_hos_doc WHERE doctorname = @ls_surg_role-hosdoc INTO  @wa_ipd_serpack-doctorid.
        ENDIF.
        wa_ipd_serpack-surgroleplayamt  = ls_surg_role-fees.
        APPEND wa_ipd_serpack TO it_ipd_serpack.
        CLEAR: wa_ipd_serpack, ls_surg_role.
      ENDLOOP.
      CLEAR : ls_surg_hd , ls_admpayer.
    ENDLOOP.
    LOOP AT final_ipd_admpackhd INTO DATA(ls_pack_hd).
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_surg_hd-admid INTO @ls_admpayer.
      LOOP AT final_ipd_admrole INTO DATA(ls_adm_role) WHERE zuuid = ls_pack_hd-zuuid
                                                        AND adm_id = ls_pack_hd-adm_id
                                                        AND patient_id = ls_pack_hd-patient_id
                                                        AND admpack = ls_pack_hd-admpack.
        SELECT SINGLE department FROM zbhead_hierar_hd WHERE matdes =  @ls_adm_role-admpack INTO  @wa_ipd_serpack-surgtype.
        wa_ipd_serpack-typeofcase       = ls_admpayer-adm_status.
        wa_ipd_serpack-admid            = ls_pack_hd-adm_id.
        wa_ipd_serpack-patientid        = ls_admpayer-patient_id.
        wa_ipd_serpack-patientname      = ls_admpayer-full_name.
        wa_ipd_serpack-payer            = ls_admpayer-payer.
        wa_ipd_serpack-payeruhid        = ls_admpayer-payerid.
        wa_ipd_serpack-payername        = ls_admpayer-payeruhid.
        wa_ipd_serpack-surgdate         = ls_pack_hd-validfrom.
        wa_ipd_serpack-surgname         = ls_pack_hd-admpack_dtl.
*        wa_ipd_serpack-surgtype         = ls_pack_hd-.
        wa_ipd_serpack-surgrole         = ls_adm_role-rolepl.
        wa_ipd_serpack-doctorname       = ls_adm_role-hosdoc.
        IF ls_adm_role-doctorid IS NOT INITIAL.
          wa_ipd_serpack-doctorid         = ls_adm_role-doctorid.
        ELSE.
          SELECT SINGLE doctorid FROM zvh_hospital_doc WHERE doctorname = @ls_adm_role-hosdoc INTO  @wa_ipd_serpack-doctorid.
        ENDIF.
        wa_ipd_serpack-surgroleplayamt  = ls_pack_hd-pack_amount.
        APPEND wa_ipd_serpack TO it_ipd_serpack.
        CLEAR: wa_ipd_serpack, ls_adm_role .
      ENDLOOP.
      CLEAR : ls_pack_hd, ls_admpayer.
    ENDLOOP.
****************************************************************OPD CLINIC BOOKING*******************************************************************
    LOOP AT lt_clinic_book INTO DATA(ls_opd_clinic) WHERE refundstatus IS INITIAL.
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill  =  @ls_opd_clinic-opd_id
                                     AND payer = @ls_opd_clinic-payer
                                     AND payeruhid = @ls_opd_clinic-payeruhid INTO @DATA(ls_opd_bill) .
      DATA(lv_spec) = to_upper( ls_opd_clinic-spec ).
*      ls_opd_clinic-doctorid = |{ ls_opd_clinic-doctorid ALPHA = OUT }|.
      IF lv_spec  = 'CARDIOLOGY'.
        SELECT SINGLE cardiology FROM zdoc_acco_opd
        WHERE doctorid = @ls_opd_clinic-doctorid
        AND payercat = @ls_opd_clinic-payer
        AND payerid = @ls_opd_clinic-payeruhid
        AND typecase = @ls_opd_bill-typeofcase
        INTO @DATA(ls_card_perc).
        IF ls_card_perc IS INITIAL.
          SELECT SINGLE cardiology FROM zdoc_acco_opd
          WHERE doctorid = @ls_opd_clinic-doctorid
          AND payercat = @ls_opd_clinic-payer
          AND payerid IS INITIAL
          AND typecase = @ls_opd_bill-typeofcase
          AND role IS INITIAL INTO @ls_card_perc.
        ENDIF.
*        IF ls_opd_clinic-d
        ls_final-accodate = ls_opd_clinic-book_date.
        ls_final-billno = ls_opd_clinic-opd_id.
        ls_final-patientid = ls_opd_bill-patient_id.
        ls_final-patientname = ls_opd_bill-pat_name.
        ls_final-payername = ls_opd_bill-payername.
        ls_final-doctordept = ls_opd_clinic-spec.
        ls_final-doctorid = ls_opd_clinic-doctorid.
        ls_final-doctorname = ls_opd_clinic-docname.
        ls_final-packageamt = ls_opd_clinic-amount.
        ls_final-billcharge = ( ls_opd_clinic-amount * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final , ls_card_perc.

      ELSEIF lv_spec = 'PAEDIATRIC'
          OR lv_spec = 'PAEDIATRIC RHEUMATOLOGY'
          OR lv_spec = 'PAEDIATRIC NEPHROLOGY'
          OR lv_spec = 'PAEDIATRICS'
          OR lv_spec = 'PAEDIATRIC PSYCHIATRY'
          OR lv_spec = 'PAEDIATRIC ENDOCRINOLOGY'
          OR lv_spec = 'PAEDIATRIC NEUROLOGY'
          OR lv_spec = 'PAEDIATRIC  PULMONOLOGY'
          OR lv_spec = 'PAEDIATRIC CARDIOLOGY'
          OR lv_spec = 'PAEDIATRIC MEDICINE'
          OR lv_spec = 'PAEDIATRIC CRITICAL CARE'
          OR lv_spec = 'PAEDIATRIC GASTROENTEROLOOGY'
          OR lv_spec = 'PAEDIATRIC HEMATO ONCOLOGY'
          OR lv_spec = 'PAEDIATRIC ORTHOPAEDIC'
          OR lv_spec = 'PAEDIATRIC RHEUMATOLOGY'
          OR lv_spec = 'PAEDIATRIC SURGERY'
          .
        SELECT SINGLE padeatrict FROM zdoc_acco_opd
        WHERE doctorid = @ls_opd_clinic-doctorid
        AND payercat = @ls_opd_clinic-payer
        AND payerid = @ls_opd_clinic-payeruhid
        AND typecase = @ls_opd_bill-typeofcase
        INTO @DATA(ls_paed_perc).
        IF ls_paed_perc IS INITIAL.
          SELECT SINGLE padeatrict FROM zdoc_acco_opd
           WHERE doctorid = @ls_opd_clinic-doctorid
          AND payercat = @ls_opd_clinic-payer
          AND payerid IS INITIAL
          AND typecase = @ls_opd_bill-typeofcase
          INTO @ls_paed_perc.
        ENDIF.
        ls_final-accodate = ls_opd_clinic-book_date.
        ls_final-billno = ls_opd_clinic-opd_id.
        ls_final-patientid = ls_opd_bill-patient_id.
        ls_final-patientname = ls_opd_bill-pat_name.
        ls_final-payername = ls_opd_bill-payername.
        ls_final-doctordept = ls_opd_clinic-spec.
        ls_final-doctorid = ls_opd_clinic-doctorid.
        ls_final-doctorname = ls_opd_clinic-docname.
        ls_final-packageamt = ls_opd_clinic-amount.
        ls_final-billcharge = ( ls_opd_clinic-amount * ( ls_paed_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final ,ls_paed_perc .

      ELSEIF lv_spec = 'HEMATOLOGY'
          OR lv_spec = 'HEMATO ONCO'.
        SELECT SINGLE hematologist FROM zdoc_acco_opd
        WHERE doctorid = @ls_opd_clinic-doctorid
        AND payercat = @ls_opd_clinic-payer
        AND payerid = @ls_opd_clinic-payeruhid
        AND typecase = @ls_opd_bill-typeofcase
        INTO @DATA(ls_hema_perc).
        IF ls_hema_perc IS INITIAL.
          SELECT SINGLE hematologist FROM zdoc_acco_opd
          WHERE doctorid = @ls_opd_clinic-doctorid
          AND payercat = @ls_opd_clinic-payer
          AND payerid IS INITIAL
          AND typecase = @ls_opd_bill-typeofcase
          INTO @ls_hema_perc.
        ENDIF.
        ls_final-accodate = ls_opd_clinic-book_date.
        ls_final-billno = ls_opd_clinic-opd_id.
        ls_final-patientid = ls_opd_bill-patient_id.
        ls_final-patientname = ls_opd_bill-pat_name.
        ls_final-payername = ls_opd_bill-payername.
        ls_final-doctordept = ls_opd_clinic-spec.
        ls_final-doctorid = ls_opd_clinic-doctorid.
        ls_final-doctorname = ls_opd_clinic-docname.
        ls_final-packageamt = ls_opd_clinic-amount.
        ls_final-billcharge = ( ls_opd_clinic-amount * ( ls_hema_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final, ls_hema_perc .

      ELSE. " General
        SELECT SINGLE general_per FROM zdoc_acco_opd
        WHERE doctorid = @ls_opd_clinic-doctorid
        AND payercat = @ls_opd_clinic-payer
        AND payerid = @ls_opd_clinic-payeruhid
        AND typecase = @ls_opd_bill-typeofcase
        INTO @DATA(ls_gen_perc).
        IF ls_gen_perc IS INITIAL.
          SELECT SINGLE general_per FROM zdoc_acco_opd
          WHERE doctorid = @ls_opd_clinic-doctorid
          AND payercat = @ls_opd_clinic-payer
          AND payerid IS INITIAL
          AND typecase = @ls_opd_bill-typeofcase
          INTO @ls_gen_perc.
        ENDIF.
        ls_final-accodate = ls_opd_clinic-book_date.
        ls_final-billno = ls_opd_clinic-opd_id.
        ls_final-patientid = ls_opd_bill-patient_id.
        ls_final-patientname = ls_opd_bill-pat_name.
        ls_final-payername = ls_opd_bill-payername.
        ls_final-doctordept = ls_opd_clinic-spec.
        ls_final-doctorid = ls_opd_clinic-doctorid.
        ls_final-doctorname = ls_opd_clinic-docname.
        ls_final-packageamt = ls_opd_clinic-amount.
        ls_final-billcharge = ( ls_opd_clinic-amount * ( ls_gen_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final, ls_gen_perc .
      ENDIF.
    ENDLOOP.
    """""""""""""""""""""""""""""""""""""""END OF OPD CLINIC BOOKING"""""""""""""""""""""""""""""""""""""""""""""""
****************************************************************OPD SERVICE**************************************************************************
    LOOP AT it_opd_serpack INTO DATA(ls_opdserpack).
      ls_opdserpack-doctorid = |{ ls_opdserpack-doctorid ALPHA = OUT }|.
      IF ls_opdserpack-docfee_appl = abap_true.
        IF ls_opdserpack-dept = 'REF'.
          SELECT SINGLE reference , referal_fix_rate FROM zdoc_acco_opd
           WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid = @ls_opdserpack-payeruhid
            AND typecase = @ls_opdserpack-typeofcase
            INTO @DATA(ls_ref_perc).
          IF ls_ref_perc IS INITIAL.
            SELECT SINGLE reference , referal_fix_rate FROM zdoc_acco_opd
             WHERE doctorid = @ls_opdserpack-doctorid
             AND payercat = @ls_opdserpack-payer
             AND payerid IS INITIAL
             AND typecase = @ls_opdserpack-typeofcase
             INTO @ls_ref_perc.
          ENDIF.
          IF ls_ref_perc-referal_fix_rate IS NOT INITIAL AND ls_ref_perc-reference IS INITIAL.
            ls_final-accodate = ls_opdserpack-billdate.
            ls_final-billno = ls_opdserpack-opbill.
            ls_final-doctorid = ls_opdserpack-doctorid.
            ls_final-doctorname = ls_opdserpack-doctorname.
            ls_final-packageamt = ls_opdserpack-amount.
            ls_final-patientid   = ls_opdserpack-patientid  .
            ls_final-patientname = ls_opdserpack-patientname.
            ls_final-payername = ls_opdserpack-payername.
*            ls_final-doctordept  = ls_opdserpack-doctordept .
            ls_final-billcharge = ls_ref_perc-referal_fix_rate. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
            ls_final-docqty = 1.
            ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
            ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
            ls_final-netamt = ls_final-grossamt - ls_final-tds.
          ELSEIF ls_ref_perc-referal_fix_rate IS INITIAL AND ls_ref_perc-reference IS NOT INITIAL.
            ls_final-accodate = ls_opdserpack-billdate.
            ls_final-billno = ls_opdserpack-opbill.
            ls_final-patientid   = ls_opdserpack-patientid  .
            ls_final-patientname = ls_opdserpack-patientname.
            ls_final-payername = ls_opdserpack-payername.
            ls_final-doctorid = ls_opdserpack-doctorid.
            ls_final-doctorname = ls_opdserpack-doctorname.ls_final-packageamt = ls_opdserpack-amount.
            ls_final-billcharge = ( ls_opdserpack-amount * ( ls_ref_perc-reference / 100 ) ).
            ls_final-docqty = 1.
            ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
            ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
            ls_final-netamt = ls_final-grossamt - ls_final-tds.
            APPEND ls_final TO doc_accounting.
            CLEAR: ls_final .
          ENDIF.
        ELSEIF ls_opdserpack-dept = 'RADIAT'.
          SELECT SINGLE radiation , radiation_fix FROM zdoc_acco_opd
          WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid = @ls_opdserpack-payeruhid
            AND typecase = @ls_opdserpack-typeofcase
            INTO @DATA(ls_rad_perc).
          IF ls_rad_perc IS INITIAL.
            SELECT SINGLE radiation , radiation_fix FROM zdoc_acco_opd
         WHERE doctorid = @ls_opdserpack-doctorid
           AND payercat = @ls_opdserpack-payer
           AND payerid IS INITIAL
           AND typecase = @ls_opdserpack-typeofcase
           INTO @ls_rad_perc.
          ENDIF.
          IF ls_rad_perc-radiation_fix IS NOT INITIAL AND ls_rad_perc-radiation IS INITIAL.
            ls_final-servicetype = 'OPD'.
            ls_final-accodate = ls_opdserpack-billdate.
            ls_final-billno = ls_opdserpack-opbill.
            ls_final-doctorid = ls_opdserpack-doctorid.
            ls_final-doctorname = ls_opdserpack-doctorname.
            ls_final-packageamt = ls_opdserpack-amount.
            ls_final-patientid   = ls_opdserpack-patientid  .
            ls_final-patientname = ls_opdserpack-patientname.
            ls_final-payername = ls_opdserpack-payername.
            ls_final-opdprocedure = ls_opdserpack-matdes.
            ls_final-billcharge = ls_rad_perc-radiation_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
            ls_final-docqty = 1.
            ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
            ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
            ls_final-netamt = ls_final-grossamt - ls_final-tds.
            APPEND ls_final TO doc_accounting.
            CLEAR: ls_final .
          ELSEIF ls_rad_perc-radiation_fix IS INITIAL AND ls_rad_perc-radiation IS NOT INITIAL.
            ls_final-servicetype = 'OPD'.
            ls_final-accodate = ls_opdserpack-billdate.
            ls_final-billno = ls_opdserpack-opbill.
            ls_final-doctorid = ls_opdserpack-doctorid.
            ls_final-doctorname = ls_opdserpack-doctorname.
            ls_final-packageamt = ls_opdserpack-amount.
            ls_final-patientid   = ls_opdserpack-patientid  .
            ls_final-patientname = ls_opdserpack-patientname.
            ls_final-payername = ls_opdserpack-payername.
            ls_final-opdprocedure = ls_opdserpack-matdes.
            ls_final-billcharge = ( ls_opdserpack-amount * ( ls_rad_perc-radiation / 100 ) ).
            ls_final-docqty = 1.
            ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
            ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
            ls_final-netamt = ls_final-grossamt - ls_final-tds.
            APPEND ls_final TO doc_accounting.
            CLEAR: ls_final .
          ENDIF.
        ELSEIF ls_opdserpack-dept =  'CHEMO'.
          SELECT SINGLE chemo FROM zdoc_acco_opd
           WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid = @ls_opdserpack-payeruhid
            AND typecase = @ls_opdserpack-typeofcase INTO @DATA(ls_chemo_fix).
          IF ls_chemo_fix IS INITIAL.
            SELECT SINGLE chemo FROM zdoc_acco_opd
           WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid IS INITIAL
            AND typecase = @ls_opdserpack-typeofcase INTO @ls_chemo_fix.
          ENDIF.
          ls_final-servicetype = 'OPD'.
          ls_final-accodate = ls_opdserpack-billdate.
          ls_final-billno = ls_opdserpack-opbill.
          ls_final-patientid   = ls_opdserpack-patientid  .
          ls_final-patientname = ls_opdserpack-patientname.
          ls_final-doctorid = ls_opdserpack-doctorid.
          ls_final-doctorname = ls_opdserpack-doctorname.
          ls_final-packageamt = ls_opdserpack-amount.
          ls_final-payername = ls_opdserpack-payername.
          ls_final-opdprocedure = ls_opdserpack-matdes.
          ls_final-billcharge = ls_chemo_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
          ls_final-docqty = 1.
          ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
          ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
          ls_final-netamt = ls_final-grossamt - ls_final-tds.
          APPEND ls_final TO doc_accounting.
          CLEAR: ls_final .
        ELSEIF ls_opdserpack-dept =  'PETCT'.
          SELECT SINGLE pet_chrg_pat FROM zdoc_acco_opd
            WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid = @ls_opdserpack-payeruhid
            AND typecase = @ls_opdserpack-typeofcase INTO @DATA(ls_pet_fix).
          IF ls_pet_fix IS INITIAL.
            SELECT SINGLE pet_chrg_pat FROM zdoc_acco_opd
                        WHERE doctorid = @ls_opdserpack-doctorid
                        AND payercat = @ls_opdserpack-payer
                        AND payerid IS INITIAL
                        AND typecase = @ls_opdserpack-typeofcase INTO @ls_pet_fix.
          ENDIF.
          ls_final-servicetype = 'OPD'.
          ls_final-accodate = ls_opdserpack-billdate.
          ls_final-billno = ls_opdserpack-opbill.
          ls_final-patientid   = ls_opdserpack-patientid  .
          ls_final-patientname = ls_opdserpack-patientname.
          ls_final-payername = ls_opdserpack-payername.
          ls_final-doctorid = ls_opdserpack-doctorid.
          ls_final-doctorname = ls_opdserpack-doctorname.
          ls_final-packageamt = ls_opdserpack-amount.
          ls_final-opdprocedure = ls_opdserpack-matdes.
          ls_final-billcharge = ls_pet_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
          ls_final-docqty = 1.
          ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
          ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
          ls_final-netamt = ls_final-grossamt - ls_final-tds.
          APPEND ls_final TO doc_accounting.
          CLEAR: ls_final .
        ELSEIF ls_opdserpack-dept =  'BLDCLI'.
          SELECT SINGLE bladdercl FROM zdoc_acco_opd
            WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid = @ls_opdserpack-payeruhid
            AND typecase = @ls_opdserpack-typeofcase INTO @DATA(ls_bladder_fix).
          IF ls_bladder_fix IS INITIAL.
            SELECT SINGLE bladdercl FROM zdoc_acco_opd
            WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid IS INITIAL
            AND typecase = @ls_opdserpack-typeofcase INTO @ls_bladder_fix.
          ENDIF.
          ls_final-servicetype = 'OPD'.
          ls_final-accodate = ls_opdserpack-billdate.
          ls_final-billno = ls_opdserpack-opbill.
          ls_final-patientid   = ls_opdserpack-patientid  .
          ls_final-patientname = ls_opdserpack-patientname.
          ls_final-payername = ls_opdserpack-payername.
          ls_final-doctorid = ls_opdserpack-doctorid.
          ls_final-doctorname = ls_opdserpack-doctorname.
          ls_final-packageamt = ls_opdserpack-amount.
          ls_final-opdprocedure = ls_opdserpack-matdes.
          ls_final-billcharge = ls_bladder_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
          ls_final-docqty = 1.
          ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
          ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
          ls_final-netamt = ls_final-grossamt - ls_final-tds.
          APPEND ls_final TO doc_accounting.
          CLEAR: ls_final .
        ENDIF.
      ENDIF.
      IF ls_opdserpack-dept =  'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd
              WHERE doctorid = @ls_opdserpack-doctorid
            AND payercat = @ls_opdserpack-payer
            AND payerid = @ls_opdserpack-payeruhid
            AND typecase = @ls_opdserpack-typeofcase INTO @DATA(ls_pshy_fix).
        IF ls_pshy_fix IS INITIAL.
          SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd
            WHERE doctorid = @ls_opdserpack-doctorid
          AND payercat = @ls_opdserpack-payer
          AND payerid = @ls_opdserpack-payeruhid
          AND typecase = @ls_opdserpack-typeofcase INTO @ls_pshy_fix.
        ENDIF.
        ls_final-servicetype = 'OPD'.
        ls_final-accodate = ls_opdserpack-billdate.
        ls_final-billno = ls_opdserpack-opbill.
        ls_final-patientid   = ls_opdserpack-patientid  .
        ls_final-patientname = ls_opdserpack-patientname.
        ls_final-payername = ls_opdserpack-payername.
        ls_final-doctorid = ls_opdserpack-doctorid.
        ls_final-doctorname = ls_opdserpack-doctorname.
        ls_final-packageamt = ls_opdserpack-amount.
        ls_final-opdprocedure = ls_opdserpack-matdes.
        ls_final-billcharge = ls_pshy_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final .
      ENDIF.
    ENDLOOP.
    """""""""""""""""""""""""""""""""""""""END OF OPD SERVICE"""""""""""""""""""""""""""""""""""""""""""""""
***********************************************************IPD DOCTOR VISIT***************************************************************************
    LOOP AT final_ipd_doctor INTO DATA(ls_doctor).
      SELECT SINGLE upper( description ) FROM ztb039 WHERE type = @ls_doctor-doctype INTO @lv_spec.
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_doctor-adm_id INTO @DATA(ipd_adm).
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_doctor-adm_id INTO @DATA(ipd_dischward).
      SELECT SINGLE * FROM zipd_doctor WHERE patient_id = @ls_doctor-patient_id
                                       AND   adm_id     = @ls_doctor-adm_id
                                       AND   vdate      = @ls_doctor-vdate  INTO @DATA(ls_doc_hd) .
      ls_doctor-doc_visit_id = |{ ls_doctor-doc_visit_id ALPHA = OUT }|.
      IF lv_spec  = 'CARDIOLOGY'.
        SELECT SINGLE cardiology FROM zdoc_acco_ipd
        WHERE doctorid = @ls_doctor-doc_visit_id
        AND payercat = @ipd_adm-payer
        AND payerid = @ipd_adm-payerid
        AND typecase = @ipd_adm-adm_status
        INTO @ls_card_perc.
        IF ls_card_perc IS INITIAL.
          SELECT SINGLE cardiology FROM zdoc_acco_ipd
          WHERE doctorid = @ls_doctor-doc_visit_id
          AND payercat = @ipd_adm-payer
          AND payerid IS INITIAL
          AND typecase = @ipd_adm-adm_status
          INTO @ls_card_perc.
        ENDIF.
        ls_final-accodate = ls_doctor-vdate.
        ls_final-billno = ls_doctor-adm_id.
        ls_final-patientid   = ls_doctor-patient_id  .
        ls_final-patientname = ls_doc_hd-fullname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = lv_spec.
        ls_final-doctorid = ls_doctor-doc_visit_id.
        ls_final-doctorname = ls_doctor-doc_name.
        ls_final-packageamt = ls_doctor-charge.
        ls_final-billcharge = ( ls_doctor-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final , ls_card_perc.

      ELSEIF lv_spec = 'PAEDIATRIC'
          OR lv_spec = 'PAEDIATRIC RHEUMATOLOGY'
          OR lv_spec = 'PAEDIATRIC NEPHROLOGY'
          OR lv_spec = 'PAEDIATRICS'
          OR lv_spec = 'PAEDIATRIC PSYCHIATRY'
          OR lv_spec = 'PAEDIATRIC ENDOCRINOLOGY'
          OR lv_spec = 'PAEDIATRIC NEUROLOGY'
          OR lv_spec = 'PAEDIATRIC  PULMONOLOGY'
          OR lv_spec = 'PAEDIATRIC CARDIOLOGY'
          OR lv_spec = 'PAEDIATRIC MEDICINE'
          OR lv_spec = 'PAEDIATRIC CRITICAL CARE'
          OR lv_spec = 'PAEDIATRIC GASTROENTEROLOOGY'
          OR lv_spec = 'PAEDIATRIC HEMATO ONCOLOGY'
          OR lv_spec = 'PAEDIATRIC ORTHOPAEDIC'
          OR lv_spec = 'PAEDIATRIC RHEUMATOLOGY'
          OR lv_spec = 'PAEDIATRIC SURGERY'
          .
        SELECT SINGLE padeatrict FROM zdoc_acco_ipd
        WHERE doctorid = @ls_doctor-doc_visit_id
        AND payercat = @ipd_adm-payer
        AND payerid = @ipd_adm-payerid
        AND typecase = @ipd_adm-adm_status
        INTO @ls_paed_perc.
        IF ls_paed_perc IS INITIAL.
          SELECT SINGLE padeatrict FROM zdoc_acco_ipd
          WHERE doctorid = @ls_doctor-doc_visit_id
          AND payercat = @ipd_adm-payer
          AND payerid IS INITIAL
          AND typecase = @ipd_adm-adm_status
          INTO @ls_paed_perc.
        ENDIF.
        ls_final-accodate = ls_doctor-vdate.
        ls_final-billno = ls_doctor-adm_id.
        ls_final-patientid   = ls_doctor-patient_id  .
        ls_final-patientname = ls_doc_hd-fullname.
        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.
        ls_final-doctordept = lv_spec.
        ls_final-doctorid = ls_doctor-doc_visit_id.
        ls_final-doctorname = ls_doctor-doc_name.
        ls_final-packageamt = ls_doctor-charge.
        ls_final-billcharge = ( ls_doctor-charge * ( ls_paed_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final, ls_paed_perc .

      ELSEIF lv_spec = 'HEMATOLOGY'
          OR lv_spec = 'HEMATO ONCO'.
        SELECT SINGLE hematologist FROM zdoc_acco_ipd
        WHERE doctorid = @ls_doctor-doc_visit_id AND payercat = @ipd_adm-payer AND payerid = @ipd_adm-payerid
        AND typecase = @ipd_adm-adm_status INTO @ls_hema_perc.
        ls_final-accodate = ls_doctor-vdate.
        ls_final-billno = ls_doctor-adm_id.
        ls_final-patientid   = ls_doctor-patient_id  .
        ls_final-patientname = ls_doc_hd-fullname.
        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.
        ls_final-doctordept = lv_spec.
        ls_final-doctorid = ls_doctor-doc_visit_id.
        ls_final-doctorname = ls_doctor-doc_name.
        ls_final-packageamt = ls_doctor-charge.
        ls_final-billcharge = ( ls_doctor-charge * ( ls_hema_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final, ls_hema_perc, ls_doctor .

      ELSE. " General
        SELECT SINGLE general_per FROM zdoc_acco_ipd
        WHERE doctorid = @ls_doctor-doc_visit_id
        AND payercat = @ipd_adm-payer
        AND payerid = @ipd_adm-payerid
        AND typecase = @ipd_adm-adm_status INTO @ls_gen_perc.
        IF ls_gen_perc IS INITIAL.
          SELECT SINGLE general_per FROM zdoc_acco_ipd
          WHERE doctorid = @ls_doctor-doc_visit_id
          AND payercat = @ipd_adm-payer
          AND payerid IS INITIAL
          AND typecase = @ipd_adm-adm_status INTO @ls_gen_perc.
        ENDIF.
        ls_final-accodate = ls_doctor-vdate.
        ls_final-billno = ls_doctor-adm_id.
        ls_final-patientid   = ls_doctor-patient_id  .
        ls_final-patientname = ls_doc_hd-fullname.
        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.
        ls_final-doctordept = lv_spec.
        ls_final-doctorid = ls_doctor-doc_visit_id.
        ls_final-doctorname = ls_doctor-doc_name.
        ls_final-packageamt = ls_doctor-charge.
        ls_final-billcharge = ( ls_doctor-charge * ( ls_gen_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: lv_spec, ls_final .
      ENDIF.
      CLEAR : ipd_adm, ipd_dischward, ls_doc_hd, ls_doctor, ls_gen_perc.
    ENDLOOP.
    """""""""""""""""""""""""""""""""""""""END OF IPD CLINIC DOCTOR VISIT"""""""""""""""""""""""""""""""""""""""""""""""
******************************************************************IPD SERVICE REQUEST****************************************************************
    LOOP AT final_spr_item INTO DATA(ls_spr_item) WHERE matnr = '140002056' .
      ls_spr_item-doctorid = |{ ls_spr_item-doctorid ALPHA = OUT }|.
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_spr_item-adm_id INTO @ipd_adm.
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_spr_item-adm_id INTO @ipd_dischward.
      SELECT SINGLE pshysiotherapy FROM zdoc_acco_ipd
                   WHERE doctorid = @ls_spr_item-doctorid
                     AND payercat = @ipd_adm-payer
                     AND payerid = @ipd_adm-payerid
                     AND typecase = @ipd_adm-adm_status INTO @DATA(ls_pshyipd_fix).
      IF ls_pshyipd_fix IS INITIAL.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_ipd
      WHERE doctorid = @ls_spr_item-doctorid
        AND payercat = @ipd_adm-payer
        AND payerid IS INITIAL
        AND typecase = @ipd_adm-adm_status INTO @ls_pshyipd_fix.
      ENDIF.
      ls_final-servicetype = 'IPD'.
      ls_final-accodate = ls_spr_item-zdate.
      ls_final-admid    = ls_spr_item-adm_id.
      ls_final-patientid   = ipd_adm-patient_id  .
      ls_final-patientname = ipd_adm-full_name.
      ls_final-payername = ipd_adm-payeruhid.
      ls_final-admid = ipd_adm-adm_id.
      ls_final-admdate =  ipd_adm-eff_date.
      ls_final-disdate = ipd_dischward-zeffectdt.
*      ls_final-doctordept  = lv_spec.
      ls_final-billno = ls_spr_item-sprno.
      ls_final-doctorid = ls_spr_item-doctorid.
      ls_final-doctorname = ls_spr_item-doctorname.
      ls_final-packageamt = ls_spr_item-charge * ls_spr_item-zqty.
      ls_final-opdprocedure = ls_spr_item-sarvpackage.
      ls_final-billcharge = ls_pshyipd_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
      ls_final-docqty = 1.
      ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
      ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
      ls_final-netamt = ls_final-grossamt - ls_final-tds.
      APPEND ls_final TO doc_accounting.
      CLEAR: ls_final .
      CLEAR : ipd_adm, ipd_dischward, ls_spr_item.
    ENDLOOP.
    """""""""""""""""""""""""""""""""""""""END OF IPD SERVICE REQUEST""""""""""""""""""""""""""""""""""""""""""""""
*******************************************************************IPD PACKAGE & SURGERY*********************************************************
    LOOP AT it_ipd_serpack INTO DATA(ls_ipd_serpack).
      READ TABLE it_imp INTO DATA(ls_imp) WHERE admid = ls_ipd_serpack-admid AND patientid = ls_ipd_serpack-patientid .
      ls_final-ipdprocedure = ls_imp-implantamount.
      ls_ipd_serpack-doctorid = |{ ls_ipd_serpack-doctorid ALPHA = OUT }|.
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_ipd_serpack-admid INTO @ipd_adm.
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_ipd_serpack-admid INTO @ipd_dischward.
      IF ls_ipd_serpack-surgtype = 'RADIA'.
        SELECT SINGLE radiation , radiation_fix FROM zdoc_acco_ipd
        WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_rad_ipdperc).
        IF ls_rad_ipdperc IS INITIAL.
          SELECT SINGLE radiation , radiation_fix FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_rad_ipdperc.
        ENDIF.
        IF ls_rad_ipdperc-radiation_fix IS NOT INITIAL AND ls_rad_ipdperc-radiation IS INITIAL.
          ls_final-servicetype = 'IPD'.
          ls_final-accodate = ls_ipd_serpack-surgdate.
          ls_final-billno = ls_ipd_serpack-admid.
          ls_final-patientid  = ls_ipd_serpack-patientid.
          ls_final-patientname = ls_ipd_serpack-patientname.

          ls_final-payername = ipd_adm-payeruhid.
          ls_final-admid = ipd_adm-adm_id.
          ls_final-admdate =  ipd_adm-eff_date.
          ls_final-disdate = ipd_dischward-zeffectdt.

          ls_final-doctordept = ls_ipd_serpack-doctordept.
          ls_final-doctorid = ls_ipd_serpack-doctorid.
          ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
          ls_final-ipdprocedure = ls_ipd_serpack-surgname.
*          SELECT SINGLE implantamount FROM it_imp  WHERE amdid = @ls_ipd_serpack-admid AND patientid = @ls_ipd_serpack-patientid INTO @ls_final-ipdprocedure.

          ls_final-roleplay = ls_ipd_serpack-surgrole.
          ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
          ls_final-roleplayqty = 1.

          ls_final-billcharge = ls_rad_ipdperc-radiation_fix. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
          ls_final-docqty = 1.
          ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
          ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
          ls_final-netamt = ls_final-grossamt - ls_final-tds.
          APPEND ls_final TO doc_accounting.
          CLEAR: ls_final, ls_rad_ipdperc .
        ELSEIF ls_rad_ipdperc-radiation_fix IS INITIAL AND ls_rad_ipdperc-radiation IS NOT INITIAL.
          ls_final-servicetype = 'IPD'.
          ls_final-accodate = ls_ipd_serpack-surgdate.
          ls_final-billno = ls_ipd_serpack-admid.
          ls_final-patientid  = ls_ipd_serpack-patientid.
          ls_final-patientname = ls_ipd_serpack-patientname.

          ls_final-payername = ipd_adm-payeruhid.
          ls_final-admid = ipd_adm-adm_id.
          ls_final-admdate =  ipd_adm-eff_date.
          ls_final-disdate = ipd_dischward-zeffectdt.

          ls_final-doctordept = ls_ipd_serpack-doctordept.
          ls_final-doctorid = ls_ipd_serpack-doctorid.
          ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
          ls_final-ipdprocedure = ls_ipd_serpack-surgname.
          ls_final-roleplay = ls_ipd_serpack-surgrole.
          ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
          ls_final-roleplayqty = 1.
          ls_final-billcharge = ( ls_ipd_serpack-surgroleplayamt * ( ls_rad_ipdperc-radiation / 100 ) ).
          ls_final-docqty = 1.
          ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
          ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
          ls_final-netamt = ls_final-grossamt - ls_final-tds.
          APPEND ls_final TO doc_accounting.
          CLEAR: ls_final, ls_rad_ipdperc .
        ENDIF.
      ELSEIF ls_ipd_serpack-surgtype = 'CHEMO'.
        SELECT SINGLE chemo FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_chemo_ipdpack).
        IF ls_chemo_ipdpack IS INITIAL.
          SELECT SINGLE chemo FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_chemo_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_chemo_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_chemo_ipdpack.
*      ELSEIF ls_ipd_serpack-surgtype = 'PETCT'.

      ELSEIF ls_ipd_serpack-surgtype = 'KIDBIO'.
        SELECT SINGLE kidneybio FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_kidneybio_ipdpack).
        IF ls_kidneybio_ipdpack IS INITIAL.
          SELECT SINGLE kidneybio FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_kidneybio_ipdpack.
        ENDIF.

        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.
        ls_final-billcharge = ls_kidneybio_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_kidneybio_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'RETUX'.
        SELECT SINGLE retuximab FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole  INTO @DATA(ls_retuximab_ipdpack).
        IF ls_retuximab_ipdpack IS INITIAL.
          SELECT SINGLE retuximab FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole  INTO @ls_retuximab_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.
        ls_final-billcharge = ls_retuximab_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_retuximab_ipdpack.

      ELSEIF ls_ipd_serpack-surgtype = 'NEPURO'.
        SELECT SINGLE nephrouro FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_nephrouro_ipdpack).
        IF ls_nephrouro_ipdpack IS INITIAL.
          SELECT SINGLE nephrouro FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_nephrouro_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_nephrouro_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_nephrouro_ipdpack .

      ELSEIF ls_ipd_serpack-surgtype = 'OPEN'.
        SELECT SINGLE open_ot FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_open_ot_ipdpack).
        IF ls_open_ot_ipdpack IS INITIAL.
          SELECT SINGLE open_ot FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_open_ot_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge =  ( ls_ipd_serpack-surgroleplayamt * ( ls_open_ot_ipdpack / 100 ) ). "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_open_ot_ipdpack .

      ELSEIF ls_ipd_serpack-surgtype = 'CABG'.
        SELECT SINGLE cbg FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_cbg_ipdpack).
        IF ls_cbg_ipdpack IS INITIAL.
          SELECT SINGLE cbg FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_cbg_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge =  ( ls_ipd_serpack-surgroleplayamt * ( ls_cbg_ipdpack / 100 ) ). "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_cbg_ipdpack.

      ELSEIF ls_ipd_serpack-surgtype = 'CAG'.
        SELECT SINGLE cag FROM zdoc_acco_ipd
             WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_cag_ipdpack).
        IF ls_cag_ipdpack IS INITIAL.
          SELECT SINGLE cag FROM zdoc_acco_ipd
             WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_cag_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge =  ( ls_ipd_serpack-surgroleplayamt * ( ls_cag_ipdpack / 100 ) ). "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_cag_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'PTCASS'.
        SELECT SINGLE ptca_ss FROM zdoc_acco_ipd
                   WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_ptca_ss_ipdpack).
        IF ls_ptca_ss_ipdpack IS INITIAL.
          SELECT SINGLE ptca_ss FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_ptca_ss_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_ptca_ss_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_ptca_ss_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'PTCADS'.
        SELECT SINGLE ptca_ds FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_ptca_ds_ipdpack).
        IF ls_ptca_ds_ipdpack IS INITIAL.
          SELECT SINGLE ptca_ds FROM zdoc_acco_ipd
           WHERE doctorid = @ls_ipd_serpack-doctorid
           AND payercat = @ls_ipd_serpack-payer
           AND payerid  IS INITIAL
           AND typecase = @ls_ipd_serpack-typeofcase
           AND role = @ls_ipd_serpack-surgrole INTO @ls_ptca_ds_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_ptca_ds_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_ptca_ds_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'PTCATS'.
        SELECT SINGLE ptca_ts FROM zdoc_acco_ipd
                     WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_ptca_ts_ipdpack).
        IF ls_ptca_ts_ipdpack IS INITIAL.
          SELECT SINGLE ptca_ts FROM zdoc_acco_ipd
                     WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_ptca_ts_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_ptca_ts_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_ptca_ts_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'PPMDDR'.
        SELECT SINGLE ppm_dddr FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_ppm_dddr_ipdpack).
        IF ls_ppm_dddr_ipdpack IS INITIAL.
          SELECT SINGLE ppm_dddr FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_ppm_dddr_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_ppm_dddr_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_ppm_dddr_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'DCMRIC'.
        SELECT SINGLE dc_mri_icd FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_dc_mri_icd_ipdpack).
        IF ls_dc_mri_icd_ipdpack IS INITIAL.
          SELECT SINGLE dc_mri_icd FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_dc_mri_icd_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_dc_mri_icd_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_dc_mri_icd_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'CRTPMR'.
        SELECT SINGLE crt_p_mri FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_crt_p_mri_ipdpack).
        IF ls_crt_p_mri_ipdpack IS INITIAL.
          SELECT SINGLE crt_p_mri FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_crt_p_mri_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_crt_p_mri_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_crt_p_mri_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'CRTDMR'.
        SELECT SINGLE crt_d_mri FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_crt_d_mri_ipdpack).
        IF ls_crt_d_mri_ipdpack IS INITIAL.
          SELECT SINGLE crt_d_mri FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_crt_d_mri_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_crt_d_mri_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_crt_d_mri_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'PUVFUL'.
        SELECT SINGLE puv_fulguration FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_puv_ipdpack).
        IF ls_puv_ipdpack IS INITIAL.
          SELECT SINGLE puv_fulguration FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_puv_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_puv_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_puv_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'PYEOPEN'.
        SELECT SINGLE pyeloplastyopen FROM zdoc_acco_ipd
         WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_pyopen_ipdpack).
        IF ls_pyopen_ipdpack IS INITIAL.
          SELECT SINGLE pyeloplastyopen FROM zdoc_acco_ipd
         WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_pyopen_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_pyopen_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_pyopen_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'PYELAP'.
        SELECT SINGLE pyeloplastylap FROM zdoc_acco_ipd
         WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_pyelap_ipdpack).
        IF ls_pyelap_ipdpack IS INITIAL.
          SELECT SINGLE pyeloplastylap FROM zdoc_acco_ipd
         WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_pyelap_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_pyelap_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_pyelap_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'PDCAINJ'.
        SELECT SINGLE pd_cath_inj FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_pdcainj_ipdpack).
        IF ls_pdcainj_ipdpack IS INITIAL.
          SELECT SINGLE pd_cath_inj FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_pdcainj_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_pdcainj_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_pdcainj_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'PHIMIS'.
        SELECT SINGLE phimisis_gr_a FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_phimis_ipdpack).
        IF ls_phimis_ipdpack IS INITIAL.
          SELECT SINGLE phimisis_gr_a FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_phimis_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_phimis_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_phimis_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'HERGRB'.
        SELECT SINGLE hernia_gr_b FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_herniagrb_ipdpack).
        IF ls_herniagrb_ipdpack IS INITIAL.
          SELECT SINGLE hernia_gr_b FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_herniagrb_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_herniagrb_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_herniagrb_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'HERGRC'.
        SELECT SINGLE hernia_gr_c FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_hergrc_ipdpack).
        IF ls_hergrc_ipdpack IS INITIAL.
          SELECT SINGLE hernia_gr_c FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_hergrc_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_hergrc_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_hergrc_ipdpack.
      ELSEIF ls_ipd_serpack-surgtype = 'UDTUNI'.
        SELECT SINGLE udt_uni_open FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_udtuni_ipdpack).
        IF ls_udtuni_ipdpack IS INITIAL.
          SELECT SINGLE udt_uni_open FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_udtuni_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_udtuni_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_udtuni_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'UDTBIL'.
        SELECT SINGLE udt_bil_open FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_udtbil_ipdpack).
        IF ls_udtbil_ipdpack IS INITIAL.
          SELECT SINGLE udt_bil_open FROM zdoc_acco_ipd
            WHERE doctorid = @ls_ipd_serpack-doctorid
            AND payercat = @ls_ipd_serpack-payer
            AND payerid  IS INITIAL
            AND typecase = @ls_ipd_serpack-typeofcase
            AND role = @ls_ipd_serpack-surgrole INTO @ls_udtbil_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_udtbil_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_udtbil_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'OVERGD'.
        SELECT SINGLE overidop_gr_d FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_overgd_ipdpack).
        IF ls_overgd_ipdpack IS INITIAL.
          SELECT SINGLE overidop_gr_d FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_overgd_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_overgd_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_overgd_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'APPEND'.
        SELECT SINGLE appendix_gr_c FROM zdoc_acco_ipd
         WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_append_ipdpack).
        IF ls_append_ipdpack IS INITIAL.
          SELECT SINGLE appendix_gr_c FROM zdoc_acco_ipd
           WHERE doctorid = @ls_ipd_serpack-doctorid
            AND payercat = @ls_ipd_serpack-payer
            AND payerid  IS INITIAL
            AND typecase = @ls_ipd_serpack-typeofcase
            AND role = @ls_ipd_serpack-surgrole INTO @ls_append_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_append_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final, ls_append_ipdpack .
      ELSEIF ls_ipd_serpack-surgtype = 'CHOLEC'.
        SELECT SINGLE cholecyst_gr_c FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  = @ls_ipd_serpack-payeruhid
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @DATA(ls_cholec_ipdpack).
        IF ls_cholec_ipdpack IS INITIAL.
          SELECT SINGLE cholecyst_gr_c FROM zdoc_acco_ipd
          WHERE doctorid = @ls_ipd_serpack-doctorid
          AND payercat = @ls_ipd_serpack-payer
          AND payerid  IS INITIAL
          AND typecase = @ls_ipd_serpack-typeofcase
          AND role = @ls_ipd_serpack-surgrole INTO @ls_cholec_ipdpack.
        ENDIF.
        ls_final-servicetype = 'IPD'.
        ls_final-accodate = ls_ipd_serpack-surgdate.
        ls_final-billno = ls_ipd_serpack-admid.
        ls_final-patientid  = ls_ipd_serpack-patientid.
        ls_final-patientname = ls_ipd_serpack-patientname.

        ls_final-payername = ipd_adm-payeruhid.
        ls_final-admid = ipd_adm-adm_id.
        ls_final-admdate =  ipd_adm-eff_date.
        ls_final-disdate = ipd_dischward-zeffectdt.

        ls_final-doctordept = ls_ipd_serpack-doctordept.
        ls_final-doctorid = ls_ipd_serpack-doctorid.
        ls_final-doctorname = ls_ipd_serpack-doctorname.ls_final-packageamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-ipdprocedure = ls_ipd_serpack-surgname.

        ls_final-roleplay = ls_ipd_serpack-surgrole.
        ls_final-roleplayamt = ls_ipd_serpack-surgroleplayamt.
        ls_final-roleplayqty = 1.

        ls_final-billcharge = ls_cholec_ipdpack. "( ls_opdserpack-charge * ( ls_card_perc / 100 ) ).
        ls_final-docqty = 1.
        ls_final-grossamt = ls_final-billcharge * ls_final-docqty.
        ls_final-tds = ( ls_final-grossamt * ( 10 / 100 ) ).
        ls_final-netamt = ls_final-grossamt - ls_final-tds.
        APPEND ls_final TO doc_accounting.
        CLEAR: ls_final , ls_cholec_ipdpack.
      ENDIF.
      CLEAR: ls_ipd_serpack, ls_imp.
    ENDLOOP.
    """""""""""""""""""""""""""""""""""""""END OF IPD PACKAGE & SURGERY""""""""""""""""""""""""""""""""""""""""""""""
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(obj) = NEW zcl_doctor_accounting(  ).

    DATA : lv_fdate TYPE zdate VALUE '20260101',
           lv_tdate TYPE zdate VALUE '20260103',
           lt_table TYPE STANDARD TABLE OF ty_zdoc_fees_item.
    lt_table = obj->doc_account_handler(
                         fromdate       = lv_fdate
                          todate         = lv_tdate  ).


    DATA(lt_final) = lt_table.
    DATA(lt_result) = doc_account_handler1( fromdate = '20260101' todate = '20260103' ).

    DATA(lt_final1) = lt_result.
  ENDMETHOD.


  METHOD doc_account_handler1.
    process_opd(
      EXPORTING fromdate = fromdate
                todate   = todate
      CHANGING  doc_accounting = doc_accounting ).

    process_ipd(
      EXPORTING fromdate = fromdate
                todate   = todate
      CHANGING  doc_accounting = doc_accounting ).
  ENDMETHOD.


  METHOD get_surgery_share.
    " ==============================================================================
    "  SURGERY SHARE LOGIC (Maps Type -> Column -> Calc)
    " ==============================================================================
    DATA ls_setup TYPE zdoc_acco_ipd.

    SELECT SINGLE * FROM zdoc_acco_ipd
       WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid
         AND role = @iv_role
       INTO @ls_setup.

    IF sy-subrc <> 0.
      SELECT SINGLE * FROM zdoc_acco_ipd
        WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL
          AND role = @iv_role
        INTO @ls_setup.
    ENDIF.

    CASE iv_surgtype.
        " --- Percentage Based ---
      WHEN 'CAG'.     rv_final_amt = ( iv_base_amt * ls_setup-cag / 100 ).
      WHEN 'CABG'.    rv_final_amt = ( iv_base_amt * ls_setup-cbg / 100 ).
      WHEN 'OPEN'.    rv_final_amt = ( iv_base_amt * ls_setup-open_ot / 100 ).
      WHEN 'RADIA'.
        IF ls_setup-radiation_fix IS NOT INITIAL.
          rv_final_amt = ls_setup-radiation_fix.
        ELSE.
          rv_final_amt = ( iv_base_amt * ls_setup-radiation / 100 ).
        ENDIF.

        " --- Fixed Amount Based ---
      WHEN 'PTCASS'.  rv_final_amt = ls_setup-ptca_ss.
      WHEN 'PTCADS'.  rv_final_amt = ls_setup-ptca_ds.
      WHEN 'PTCATS'.  rv_final_amt = ls_setup-ptca_ts.
      WHEN 'CHEMO'.   rv_final_amt = ls_setup-chemo.
      WHEN 'KIDBIO'.  rv_final_amt = ls_setup-kidneybio.
      WHEN 'RETUX'.   rv_final_amt = ls_setup-retuximab.
      WHEN 'NEPURO'.  rv_final_amt = ls_setup-nephrouro.
      WHEN 'PPMDDR'.  rv_final_amt = ls_setup-ppm_dddr.
      WHEN 'DCMRIC'.  rv_final_amt = ls_setup-dc_mri_icd.
      WHEN 'CRTPMR'.  rv_final_amt = ls_setup-crt_p_mri.
      WHEN 'CRTDMR'.  rv_final_amt = ls_setup-crt_d_mri.
      WHEN 'PUVFUL'.  rv_final_amt = ls_setup-puv_fulguration.
      WHEN 'PYEOPEN'. rv_final_amt = ls_setup-pyeloplastyopen.
      WHEN 'PYELAP'.  rv_final_amt = ls_setup-pyeloplastylap.
      WHEN 'PDCAINJ'. rv_final_amt = ls_setup-pd_cath_inj.
      WHEN 'PHIMIS'.  rv_final_amt = ls_setup-phimisis_gr_a.
      WHEN 'HERGRB'.  rv_final_amt = ls_setup-hernia_gr_b.
      WHEN 'HERGRC'.  rv_final_amt = ls_setup-hernia_gr_c.
      WHEN 'UDTUNI'.  rv_final_amt = ls_setup-udt_uni_open.
      WHEN 'UDTBIL'.  rv_final_amt = ls_setup-udt_bil_open.
      WHEN 'OVERGD'.  rv_final_amt = ls_setup-overidop_gr_d.
      WHEN 'APPEND'.  rv_final_amt = ls_setup-appendix_gr_c.
      WHEN 'CHOLEC'.  rv_final_amt = ls_setup-cholecyst_gr_c.

      WHEN OTHERS.
        rv_final_amt = ( iv_base_amt * ls_setup-general_per / 100 ).
    ENDCASE.
  ENDMETHOD.


  METHOD process_opd.
    " ==============================================================================
    " 1. OPD VISITS (Clinic Book)
    " ==============================================================================
    SELECT * FROM zclinic_book
      WHERE book_date BETWEEN @fromdate AND @todate
        AND refundstatus IS INITIAL
        AND canceldate   IS INITIAL
      INTO TABLE @DATA(lt_clinic_book).

    IF lt_clinic_book IS NOT INITIAL.
      SELECT * FROM zopd_bill
        FOR ALL ENTRIES IN @lt_clinic_book
        WHERE opd_bill = @lt_clinic_book-opd_id
        INTO TABLE @DATA(lt_opd_bills).
    ENDIF.
    GET TIME STAMP FIELD DATA(systime).
    LOOP AT lt_clinic_book INTO DATA(ls_book).
      DATA(ls_bill) = VALUE #( lt_opd_bills[ opd_bill = ls_book-opd_id ] OPTIONAL ).

      " LOGIC: Fetch Percentage based on Department (Cardio, Paed, Hema, General)
      DATA(lv_perc) = get_visit_percentage(
          iv_doctorid = CONV #( ls_book-doctorid )
          iv_payer    = ls_book-payer
          iv_payerid  = ls_book-payeruhid
          iv_typecase = ls_bill-typeofcase
          iv_dept     = CONV #( ls_book-spec )
          iv_is_ipd   = abap_false
      ).

      DATA(lv_bill_charge) = ( ls_book-amount * lv_perc / 100 ).

      TRY.
          APPEND VALUE #(
            client      = sy-mandt
            uuid        = cl_system_uuid=>create_uuid_x16_static( )
            servicetype = 'OPD'
            accodate    = ls_book-book_date
            billno      = ls_book-opd_id
            patientid   = ls_bill-patient_id
            patientname = ls_bill-pat_name
            payername   = ls_bill-payername
            doctorid    = ls_book-doctorid
            doctorname  = ls_book-docname
            doctordept  = ls_book-spec
            packageamt  = ls_book-amount
            docqty      = 1
            billcharge  = lv_bill_charge
            grossamt    = lv_bill_charge
            tds         = ( lv_bill_charge * 10 / 100 )
            netamt      = ( lv_bill_charge * 90 / 100 )
            zcreatedat  = systime
          ) TO doc_accounting.
        CATCH cx_uuid_error cx_abap_context_info_error.
          "handle exception
      ENDTRY.
    ENDLOOP.

    " ==============================================================================
    " 2. OPD SERVICES (Physiotherapy Only)
    " ==============================================================================
    SELECT * FROM zservices
      WHERE book_dt BETWEEN @fromdate AND @todate
        AND refundstatus IS INITIAL
        AND sermatnr = '140002056'
      INTO TABLE @DATA(lt_services).

    IF lt_services IS NOT INITIAL.
      SELECT * FROM zopd_bill
        FOR ALL ENTRIES IN @lt_services
        WHERE opd_bill = @lt_services-opd_id
        INTO TABLE @lt_opd_bills.
    ENDIF.

    LOOP AT lt_services INTO DATA(ls_srv).
      READ TABLE lt_opd_bills INTO ls_bill WITH KEY opd_bill = ls_srv-opd_id.

      DATA(lv_fix_rate) = get_doctor_share_fixed(
         iv_doctorid = ls_srv-doctorid
         iv_payer    = ls_srv-payer
         iv_payerid  = ls_srv-payeruhid
         iv_typecase = ls_bill-typeofcase
         iv_dept     = 'PHYSIO'
         iv_is_ipd   = abap_false ).

      lv_bill_charge = lv_fix_rate.

      TRY.
          APPEND VALUE #(
            client      = sy-mandt
            uuid        = cl_system_uuid=>create_uuid_x16_static( )
            servicetype = 'OPD'
            accodate    = ls_srv-book_dt
            billno      = ls_srv-opd_id
            patientid   = ls_srv-patient_id
            payername   = ls_bill-payername
            doctorid    = ls_srv-doctorid
            doctorname  = ls_srv-doctorname
            opdprocedure = ls_srv-ser_pack
            packageamt  = ls_srv-amount
            docqty      = 1
            billcharge  = lv_bill_charge
            grossamt    = lv_bill_charge
            tds         = ( lv_bill_charge * 10 / 100 )
            netamt      = ( lv_bill_charge * 90 / 100 )
            zcreatedat  = systime
          ) TO doc_accounting.
        CATCH cx_uuid_error cx_abap_context_info_error.
          "handle exception
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_doctor_share_fixed.
    " ==============================================================================
    "  FIXED SHARE LOGIC (Physio, Chemo fixed)
    " ==============================================================================
    rv_amt = 0.
    IF iv_is_ipd = abap_false.
      IF iv_dept = 'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid INTO @rv_amt.
      ELSEIF iv_dept = 'CHEMO'.
        SELECT SINGLE chemo FROM zdoc_acco_opd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid INTO @rv_amt.
      ENDIF.
      IF rv_amt IS INITIAL.
        IF iv_dept = 'PHYSIO'. SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL INTO @rv_amt. ENDIF.
      ENDIF.
    ELSE.
      IF iv_dept = 'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_ipd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid INTO @rv_amt.
        IF rv_amt IS INITIAL. SELECT SINGLE pshysiotherapy FROM zdoc_acco_ipd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL INTO @rv_amt. ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD get_visit_percentage.
    " ==============================================================================
    "  VISIT PERCENTAGE LOGIC (Paed, Cardio, Hema, General)
    " ==============================================================================
    DATA ls_setup TYPE zdoc_acco_ipd.

    " 1. Fetch Setup Record
    IF iv_is_ipd = abap_true.
      SELECT SINGLE * FROM zdoc_acco_ipd
        WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid
        INTO @ls_setup.
      IF sy-subrc <> 0.
        SELECT SINGLE * FROM zdoc_acco_ipd
          WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL
          INTO @ls_setup.
      ENDIF.
    ELSE.
      SELECT SINGLE * FROM zdoc_acco_opd
        WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid
        INTO CORRESPONDING FIELDS OF @ls_setup.
      IF sy-subrc <> 0.
        SELECT SINGLE * FROM zdoc_acco_opd
          WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL
          INTO CORRESPONDING FIELDS OF @ls_setup.
      ENDIF.
    ENDIF.

    " 2. Determine Percentage based on Department Name
    DATA(lv_dept_upper) = to_upper( iv_dept ).

    IF lv_dept_upper = 'CARDIOLOGY'.
      rv_perc = ls_setup-cardiology.
    ELSEIF lv_dept_upper CS 'PAEDIATRIC'.
      rv_perc = ls_setup-padeatrict.
    ELSEIF lv_dept_upper CS 'HEMATOLOGY' OR lv_dept_upper CS 'HEMATO'.
      rv_perc = ls_setup-hematologist.
    ELSE.
      rv_perc = ls_setup-general_per.
    ENDIF.

    IF rv_perc IS INITIAL AND lv_dept_upper NE 'GENERAL'.
      rv_perc = ls_setup-general_per.
    ENDIF.
  ENDMETHOD.


  METHOD process_ipd.
    GET TIME STAMP FIELD DATA(systime).
    " 1. IPD DATA FETCHING
    SELECT * FROM zipd_disward WHERE zdate BETWEEN @fromdate AND @todate INTO TABLE @DATA(lt_discharges).
    IF lt_discharges IS INITIAL. RETURN. ENDIF.

    SELECT * FROM zipd_adm FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_adms).
    SELECT * FROM zipd_doc_item FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid AND cancle NE 'CANCEL' INTO TABLE @DATA(lt_visits).
    SELECT * FROM zipd_surg_hdr FOR ALL ENTRIES IN @lt_discharges WHERE admid = @lt_discharges-admissionid INTO TABLE @DATA(lt_surg_hd).
    SELECT * FROM zipd_surg_role_i FOR ALL ENTRIES IN @lt_discharges WHERE admid = @lt_discharges-admissionid AND cancel IS INITIAL INTO TABLE @DATA(lt_surg_roles).
    SELECT * FROM zipd_adm_pack_hd FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_packs_hd).
    SELECT * FROM zipd_adm_role FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid AND cancel IS INITIAL INTO TABLE @DATA(lt_pack_roles).
    SELECT * FROM zipd_adm_pack_dt FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_excl_billhead).
    SELECT * FROM zipd_adm_bill_sh FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_excl_subhead).
    SELECT * FROM zipd_spr_item FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid AND matnr = '140002056' AND cancle NE 'CANCEL' INTO TABLE @DATA(lt_spr_items).

    LOOP AT lt_adms INTO DATA(ls_adm).
      " Reconstruct Package List
      DATA lt_adm_packs LIKE lt_packs_hd.
      lt_adm_packs = VALUE #( FOR wa IN lt_packs_hd WHERE ( adm_id = ls_adm-adm_id ) ( wa ) ).

      " A. IPD VISITS
      LOOP AT lt_visits INTO DATA(ls_visit) WHERE adm_id = ls_adm-adm_id.
        DATA(lv_visit_covered) = abap_false.
        LOOP AT lt_adm_packs INTO DATA(ls_pkg).
          IF ls_visit-vdate BETWEEN ls_pkg-validfrom AND ls_pkg-validto.
            lv_visit_covered = abap_true.
            LOOP AT lt_excl_billhead INTO DATA(ls_bh) WHERE adm_id = ls_adm-adm_id AND admpack = ls_pkg-admpack AND bill_head = 'DOCTOR FEES'.
              lv_visit_covered = abap_false.
            ENDLOOP.
          ENDIF.
        ENDLOOP.

        IF lv_visit_covered = abap_false.
          DATA(lv_visit_perc) = get_visit_percentage(
             iv_doctorid = CONV #( ls_visit-doc_visit_id )
             iv_payer    = ls_adm-payer
             iv_payerid  = ls_adm-payerid
             iv_typecase = ls_adm-adm_status
             iv_dept     = CONV #( ls_visit-doctype )
             iv_is_ipd   = abap_true ).

          TRY.
              APPEND VALUE #(
                 client      = sy-mandt
                 uuid        = cl_system_uuid=>create_uuid_x16_static( )
                 servicetype = 'IPD'
                 accodate    = ls_visit-vdate
                 billno      = ls_visit-adm_id
                 admid       = ls_visit-adm_id
                 patientid   = ls_visit-patient_id
                 patientname = ls_adm-full_name
                 payername   = ls_adm-payeruhid
                 doctorid    = ls_visit-doc_visit_id
                 doctorname  = ls_visit-doc_name
                 doctordept  = ls_visit-doctype
                 packageamt  = ls_visit-charge
                 billcharge  = ( ls_visit-charge * lv_visit_perc / 100 )
                 grossamt    = ( ls_visit-charge * lv_visit_perc / 100 )
                 tds         = ( ( ls_visit-charge * lv_visit_perc / 100 ) * 10 / 100 )
                 netamt      = ( ( ls_visit-charge * lv_visit_perc / 100 ) * 90 / 100 )
                 zcreatedat  = systime
              ) TO doc_accounting.
            CATCH cx_uuid_error cx_abap_context_info_error.
              "handle exception
          ENDTRY.
        ENDIF.
      ENDLOOP.

      " B. IPD SERVICES (Physio)
      LOOP AT lt_spr_items INTO DATA(ls_spr) WHERE adm_id = ls_adm-adm_id.
        DATA(lv_spr_covered) = abap_false.
        LOOP AT lt_adm_packs INTO ls_pkg.
          IF ls_spr-zdate BETWEEN ls_pkg-validfrom AND ls_pkg-validto.
            lv_spr_covered = abap_true.
            LOOP AT lt_excl_billhead INTO ls_bh WHERE adm_id = ls_adm-adm_id AND admpack = ls_pkg-admpack AND ( bill_head = 'INVESTIGATIONS' OR bill_head = 'PHYSIOTHERAPY' ).
              lv_spr_covered = abap_false.
            ENDLOOP.
          ENDIF.
        ENDLOOP.

        IF lv_spr_covered = abap_false.
          DATA(lv_spr_fixed) = get_doctor_share_fixed(
            iv_doctorid = CONV #( ls_spr-doctorid )
            iv_payer    = ls_adm-payer
            iv_payerid  = ls_adm-payerid
            iv_typecase = ls_adm-adm_status
            iv_dept     = 'PHYSIO'
            iv_is_ipd   = abap_true ).

          TRY.
              APPEND VALUE #(
                client      = sy-mandt
                uuid        = cl_system_uuid=>create_uuid_x16_static( )
                servicetype = 'IPD'
                accodate    = ls_spr-zdate
                billno      = ls_spr-sprno
                admid       = ls_spr-adm_id
                patientid   = ls_spr-patientid
                patientname = ls_adm-full_name
                payername   = ls_adm-payeruhid
                doctorid    = ls_spr-doctorid
                doctorname  = ls_spr-doctorname
                opdprocedure = ls_spr-sarvpackage
                packageamt  = ( ls_spr-charge * ls_spr-zqty )
                docqty      = 1
                billcharge  = lv_spr_fixed
                grossamt    = lv_spr_fixed
                tds         = ( lv_spr_fixed * 10 / 100 )
                netamt      = ( lv_spr_fixed * 90 / 100 )
                zcreatedat  = systime
              ) TO doc_accounting.
            CATCH cx_uuid_error cx_abap_context_info_error.
              "handle exception
          ENDTRY.
        ENDIF.
      ENDLOOP.

      " C. SURGERIES (Package vs Actual)

      " C1. Package Roles
      LOOP AT lt_pack_roles INTO DATA(ls_prole) WHERE adm_id = ls_adm-adm_id.
        DATA(lv_pay_package) = abap_true.
        LOOP AT lt_excl_billhead INTO ls_bh WHERE adm_id = ls_adm-adm_id AND admpack = ls_prole-admpack AND bill_head = 'OPERATION CHARGES'.
          lv_pay_package = abap_false.
        ENDLOOP.
        DATA(lv_role_sub) = SWITCH string( ls_prole-rolepl WHEN 'SURGEON' THEN 'SURGEON FEES' WHEN 'ASSISTANT' THEN 'ASSISTANT FEES' WHEN 'ANESTHETIST' THEN 'ANAESTHETIST FEES' ELSE '' ).
        LOOP AT lt_excl_subhead INTO DATA(ls_sb) WHERE adm_id = ls_adm-adm_id AND admpack = ls_prole-admpack AND bill_subhead = lv_role_sub.
          lv_pay_package = abap_false.
        ENDLOOP.

        IF lv_pay_package = abap_true.
          TRY.
              APPEND VALUE #(
                client      = sy-mandt
                uuid        = cl_system_uuid=>create_uuid_x16_static( )
                servicetype = 'IPD'
                accodate    = ls_adm-eff_date
                billno      = ls_adm-adm_id
                admid       = ls_adm-adm_id
                patientid   = ls_adm-patient_id
                patientname = ls_adm-full_name
                payername   = ls_adm-payeruhid
                doctorid    = ls_prole-doctorid
                doctorname  = ls_prole-hosdoc
                roleplay    = ls_prole-rolepl
                packageamt  = ls_prole-fees
                billcharge  = ls_prole-fees
                grossamt    = ls_prole-fees
                tds         = ( ls_prole-fees * 10 / 100 )
                netamt      = ( ls_prole-fees * 90 / 100 )
                zcreatedat  = systime
              ) TO doc_accounting.
            CATCH cx_uuid_error cx_abap_context_info_error.
              "handle exception
          ENDTRY.
        ENDIF.
      ENDLOOP.

      " C2. Actual Surgeries
      LOOP AT lt_surg_hd INTO DATA(ls_surg) WHERE admid = ls_adm-adm_id.
        DATA(lv_in_pack) = abap_false.
        DATA ls_rel_pack LIKE LINE OF lt_adm_packs.
        CLEAR ls_rel_pack.

        LOOP AT lt_adm_packs INTO ls_pkg.
          IF ls_surg-sydate BETWEEN ls_pkg-validfrom AND ls_pkg-validto.
            lv_in_pack = abap_true. ls_rel_pack = ls_pkg.
          ENDIF.
        ENDLOOP.

        LOOP AT lt_surg_roles INTO DATA(ls_srole) WHERE admid = ls_surg-admid AND patientid = ls_surg-patientid AND sydate = ls_surg-sydate.
          DATA(lv_pay_actual) = abap_false.

          IF lv_in_pack = abap_false.
            lv_pay_actual = abap_true.
          ELSE.
            LOOP AT lt_excl_billhead INTO ls_bh WHERE adm_id = ls_adm-adm_id AND admpack = ls_rel_pack-admpack AND bill_head = 'OPERATION CHARGES'.
              lv_pay_actual = abap_true.
            ENDLOOP.
            lv_role_sub = SWITCH string( ls_srole-rolepl WHEN 'SURGEON' THEN 'SURGEON FEES' WHEN 'ASSISTANT' THEN 'ASSISTANT FEES' WHEN 'ANESTHETIST' THEN 'ANAESTHETIST FEES' ELSE '' ).
            LOOP AT lt_excl_subhead INTO ls_sb WHERE adm_id = ls_adm-adm_id AND admpack = ls_rel_pack-admpack AND bill_subhead = lv_role_sub.
              lv_pay_actual = abap_true.
            ENDLOOP.
          ENDIF.

          IF lv_pay_actual = abap_true.
            DATA(lv_final_amt) = get_surgery_share(
               iv_doctorid = ls_srole-doctorid
               iv_payer    = ls_adm-payer
               iv_payerid  = ls_adm-payerid
               iv_typecase = ls_adm-adm_status
               iv_surgtype = ls_surg-typeof
               iv_role     = ls_srole-rolepl
               iv_base_amt = ls_srole-fees ).

            TRY.
                APPEND VALUE #(
                  client      = sy-mandt
                  uuid        = cl_system_uuid=>create_uuid_x16_static( )
                  servicetype = 'IPD'
                  accodate    = ls_surg-sydate
                  billno      = ls_surg-admid
                  admid       = ls_surg-admid
                  patientid   = ls_surg-patientid
                  patientname = ls_surg-patname
                  payername   = ls_adm-payeruhid
                  doctorid    = ls_srole-doctorid
                  doctorname  = ls_srole-hosdoc
                  doctordept  = ls_surg-typeof
                  roleplay    = ls_srole-rolepl
                  packageamt  = ls_srole-fees
                  docqty      = 1
                  billcharge  = lv_final_amt
                  grossamt    = lv_final_amt
                  tds         = ( lv_final_amt * 10 / 100 )
                  netamt      = ( lv_final_amt * 90 / 100 )
                  zcreatedat  = systime
                ) TO doc_accounting.
              CATCH cx_uuid_error cx_abap_context_info_error.
                "handle exception
            ENDTRY.
          ENDIF.
        ENDLOOP.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

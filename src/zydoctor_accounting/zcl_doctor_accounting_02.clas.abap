CLASS zcl_doctor_accounting_02 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_zdoc_fees_item,
             client       TYPE mandt,
             uuid         TYPE uuid,
             slno         TYPE zslno,
             accodate     TYPE zdate,
             doctorname   TYPE zdocname,
             doctorid     TYPE zdoctoruid,
             doctordept   TYPE c LENGTH 40,
             payername    TYPE c LENGTH 120,
             payercat     TYPE zpayer_cat,
             payerid      TYPE zpayer,
             patientid    TYPE zpatient_id,
             patientname  TYPE c LENGTH 120,
             billno       TYPE zadm_id,
             admid        TYPE zadm_id,
             admdate      TYPE zeff_date,
             disdate      TYPE zeff_date,
             cukyfield    TYPE c LENGTH 3,
             billcharge   TYPE zamount,
             unit_field   TYPE c LENGTH 2,
             docqty       TYPE zquanty,
             servicetype  TYPE c LENGTH 3,
             opdprocedure TYPE zsurgery,
             ipdprocedure TYPE zsurgery,
             roleplay     TYPE zrole_play,
             roleplayqty  TYPE zquanty,
             roleplayamt  TYPE zamount,
             grossamt     TYPE zgross_amt,
             tds          TYPE zamount,
             netamt       TYPE zamount,
             packageamt   TYPE zamount,
             zcreatedby   TYPE abp_creation_user,
             zcreatedat   TYPE abp_creation_tstmpl,
           END OF ty_zdoc_fees_item.

    TYPES ty_doc TYPE STANDARD TABLE OF ty_zdoc_fees_item WITH EMPTY KEY.

    CLASS-METHODS: doc_account_handler
      IMPORTING
        fromdate              TYPE zdate
        todate                TYPE zdate
        opdflag               TYPE abap_boolean
        ipdflag               TYPE abap_boolean
      RETURNING
        VALUE(doc_accounting) TYPE ty_doc.

    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_package_map,
             adm_id      TYPE zadm_id,
             admpack     TYPE zipd_adm_pack_hd-admpack,
             typeof      TYPE ztypeofipd,
             validfrom   TYPE zdate,
             validto     TYPE zdate,
             surgery     TYPE abap_bool,
             pack_amount TYPE zamount,
           END OF ty_package_map.

    " --- Processing Methods ---
    CLASS-METHODS: process_opd
      IMPORTING fromdate       TYPE zdate
                todate         TYPE zdate
      CHANGING  doc_accounting TYPE ty_doc.

    CLASS-METHODS: process_opd_packages
      IMPORTING fromdate       TYPE zdate
                todate         TYPE zdate
      CHANGING  doc_accounting TYPE ty_doc.

    CLASS-METHODS: process_ipd
      IMPORTING fromdate       TYPE zdate
                todate         TYPE zdate
      CHANGING  doc_accounting TYPE ty_doc.

    " --- Calculation Helpers ---
    CLASS-METHODS: get_visit_percentage
      IMPORTING iv_doctorid    TYPE zdoctoruid
                iv_payer       TYPE zopd_bill-payer
                iv_payerid     TYPE zadm_id
                iv_typecase    TYPE zadm_status
                iv_dept        TYPE string
                iv_is_ipd      TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_perc) TYPE zdocpercentage.

    CLASS-METHODS: get_doctor_share_fixed
      IMPORTING iv_doctorid   TYPE zdoctoruid
                iv_payer      TYPE zopd_bill-payer
                iv_payerid    TYPE zadm_id
                iv_typecase   TYPE zadm_status
                iv_dept       TYPE string
                iv_is_ipd     TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_amt) TYPE zamount.

    CLASS-METHODS: get_surgery_share
      IMPORTING iv_doctorid     TYPE zdoctoruid
                iv_payer        TYPE zopd_bill-payer
                iv_payerid      TYPE zadm_id
                iv_typecase     TYPE zadm_status
                iv_surgtype     TYPE ztypeofipd
                iv_role         TYPE zrplay
                iv_base_amt     TYPE zamount
      RETURNING VALUE(rv_gross) TYPE zamount.

    CLASS-METHODS: get_dept_desc
      IMPORTING iv_doctype     TYPE string
      RETURNING VALUE(rv_desc) TYPE string.

    CLASS-METHODS: fix_doctor_details
      IMPORTING iv_name_in    TYPE string
      CHANGING  cv_doctor_id  TYPE zdoctoruid
                cv_department TYPE string.

ENDCLASS.



CLASS ZCL_DOCTOR_ACCOUNTING_02 IMPLEMENTATION.


  METHOD process_ipd.
    DATA : lv_ts        TYPE timestampl,
           lv_bill_chg  TYPE zamount,
           lv_gross_spr TYPE zamount,
           lv_ipd_gross TYPE zamount.
    DATA : lv_doc_nm TYPE string,
           lv_dept   TYPE string,
           lv_doc_id TYPE zdoctoruid.
    GET TIME STAMP FIELD lv_ts.


    " 1. Fetch IPD Data
    SELECT * FROM zipd_disward WHERE zdate BETWEEN @fromdate AND @todate INTO TABLE @DATA(lt_discharges).
    IF lt_discharges IS INITIAL. RETURN. ENDIF.

    SELECT adm_id, payer, payerid, adm_status, eff_date, patient_id, full_name, payeruhid
    FROM zipd_adm FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_adms).

    SELECT * FROM zipd_doc_item
      FOR ALL ENTRIES IN @lt_discharges
      WHERE adm_id = @lt_discharges-admissionid
        AND cancle NE 'CANCEL'

      INTO TABLE @DATA(lt_visits).

    SELECT * FROM zipd_surg_hdr FOR ALL ENTRIES IN @lt_discharges WHERE admid = @lt_discharges-admissionid INTO TABLE @DATA(lt_surg_hd).
    SELECT * FROM zipd_surg_role_i FOR ALL ENTRIES IN @lt_discharges WHERE admid = @lt_discharges-admissionid AND cancel IS INITIAL INTO TABLE @DATA(lt_surg_roles).
    SELECT * FROM zipd_adm_pack_hd FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_packs_hd).
    SELECT * FROM zipd_adm_role FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid AND cancel IS INITIAL INTO TABLE @DATA(lt_pack_roles).
    SELECT * FROM zipd_adm_pack_dt FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_excl_billhead).
    SELECT * FROM zipd_adm_bill_sh FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid INTO TABLE @DATA(lt_excl_subhead).
    SELECT * FROM zipd_spr_item FOR ALL ENTRIES IN @lt_discharges WHERE adm_id = @lt_discharges-admissionid AND matnr = '140002056' AND cancle NE 'CANCEL' INTO TABLE @DATA(lt_spr_items).

    LOOP AT lt_adms INTO DATA(ls_adm).
      DATA(ls_dis) = lt_discharges[ admissionid = ls_adm-adm_id ].
      DATA lt_adm_packs LIKE lt_packs_hd.
      lt_adm_packs = VALUE #( FOR wa IN lt_packs_hd WHERE ( adm_id = ls_adm-adm_id ) ( wa ) ).

      " ==============================================================================
      " 1. PROCESS PACKAGE ROLES
      "    Rule: ALWAYS pay based on Package Amount if a role is defined.
      "    Ignore Exclusions. Ignore if actual visit happened or not.
      " ==============================================================================
      LOOP AT lt_pack_roles INTO DATA(ls_prole) WHERE adm_id = ls_adm-adm_id.
        DATA(lv_is_surgery_role) = xsdbool( ls_prole-rolepl = 'SURGEON' OR ls_prole-rolepl = 'ASSISTANT' OR ls_prole-rolepl = 'ANESTHETIST' ).
        DATA(ls_active_pack)     = VALUE ty_package_map( ).
        DATA(lv_has_pack)        = abap_false.

        " Find Package for this role
        LOOP AT lt_adm_packs INTO DATA(ls_pkg) WHERE admpack = ls_prole-admpack.
          ls_active_pack-validfrom   = ls_pkg-validfrom.
          ls_active_pack-pack_amount = ls_pkg-pack_amount.
          ls_active_pack-admpack     = ls_pkg-admpack.
          ls_active_pack-typeof      = ls_pkg-typeof.
          lv_has_pack = abap_true.
          EXIT.
        ENDLOOP.

        IF lv_has_pack = abap_true.
          " --- CALCULATE SHARE FROM PACKAGE ---

          lv_doc_id = CONV zdoctoruid( ls_prole-doctorid ).
          lv_doc_nm = ls_prole-hosdoc.

          fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).
          DATA(lv_dept_desc) = get_dept_desc( lv_dept ).

          DATA(lv_pkg_gross) = VALUE zamount( ).

          IF lv_is_surgery_role = abap_true.
            " A. Surgery Role: Calculate using get_surgery_share (Package Mode)
            " We pass the Package Name as 'surgtype' to find package-specific rules
            lv_pkg_gross = get_surgery_share(
               iv_doctorid = lv_doc_id
               iv_payer    = ls_adm-payer
               iv_payerid  = ls_adm-payerid
               iv_typecase = ls_adm-adm_status
               iv_surgtype = ls_active_pack-typeof
               iv_role     = ls_prole-rolepl
               iv_base_amt = ls_active_pack-pack_amount ).

          ELSE.
            " B. Visit/Other Role: Calculate using get_visit_percentage (Department Mode)
            DATA(lv_vis_perc) = get_visit_percentage(
               iv_doctorid = lv_doc_id
               iv_payer    = ls_adm-payer
               iv_payerid  = ls_adm-payerid
               iv_typecase = ls_adm-adm_status
               iv_dept     = lv_dept
               iv_is_ipd   = abap_true ).

            lv_pkg_gross = ( ls_active_pack-pack_amount * lv_vis_perc / 100 ).
          ENDIF.

          TRY.
              APPEND VALUE #(
                client      = sy-mandt
                uuid        = cl_system_uuid=>create_uuid_x16_static( )
                servicetype = 'IPD'
                accodate    = ls_active_pack-validfrom
                billno      = ls_adm-adm_id
                admid       = ls_adm-adm_id
                admdate     = ls_adm-eff_date
                disdate     = ls_dis-zdate
                patientid   = ls_adm-patient_id
                patientname = ls_adm-full_name
                payername   = ls_adm-payeruhid
                doctorid    = lv_doc_id
                doctorname = to_upper(  ls_prole-hosdoc )
                doctordept  = lv_dept_desc
                ipdprocedure = ls_active_pack-admpack
                roleplay    = ls_prole-rolepl
                roleplayqty = 1
                roleplayamt = lv_pkg_gross
                packageamt  = ls_active_pack-pack_amount
                billcharge  = lv_pkg_gross
                grossamt    = lv_pkg_gross
                tds         = lv_pkg_gross * '0.10'
                netamt      = lv_pkg_gross * '0.90'
                zcreatedat  = lv_ts
              ) TO doc_accounting.
            CATCH cx_uuid_error.
          ENDTRY.
          CLEAR : lv_doc_id, lv_dept_desc, lv_dept.
        ENDIF.
      ENDLOOP.

      " ==============================================================================
      " 2. ACTUAL VISITS (Only if OUTSIDE Package Dates OR Excluded from Package)
      "    If date is inside package AND included, we skip (covered by step 1).
      "    If date is inside package BUT excluded, we process here.
      " ==============================================================================
      DATA: ls_prev_visit LIKE LINE OF lt_visits.
      DATA: lv_vis_qty   TYPE zquanty,
            lv_vis_gross TYPE zamount,
            lv_vis_amt   TYPE zamount.
      CLEAR: ls_prev_visit, lv_vis_qty, lv_vis_amt.

      LOOP AT lt_visits INTO DATA(ls_ind_visit) WHERE adm_id = ls_adm-adm_id.

        " --- LOGIC CHANGE START ---
        " Check if this visit is effectively covered by a package
        DATA(lv_is_covered) = abap_false.

        LOOP AT lt_adm_packs INTO DATA(ls_pkg_check).
          IF ls_ind_visit-sdate BETWEEN ls_pkg_check-validfrom AND ls_pkg_check-validto.
            " 1. Assume it is covered because it is in date range
            lv_is_covered = abap_true.

            " 2. Check if 'DOCTOR FEES' is explicitly EXCLUDED
            LOOP AT lt_excl_billhead INTO DATA(ls_bh_check)
               WHERE adm_id = ls_adm-adm_id
                 AND admpack = ls_pkg_check-admpack
                 AND bill_head = 'DOCTOR FEES'.
              " It is excluded, so it is NOT covered by package. Pay Actuals.
              lv_is_covered = abap_false.
            ENDLOOP.

            " If we found a package that definitely covers it, stop looking.
            IF lv_is_covered = abap_true.
              EXIT.
            ENDIF.
          ENDIF.
        ENDLOOP.

        " If covered by package, SKIP (Paid in Section 1).
        " If Not in package OR Excluded, PROCESS (Pay Actuals).
        IF lv_is_covered = abap_true. CONTINUE. ENDIF.
        " --- LOGIC CHANGE END ---

        " Aggregation Logic
        IF ls_prev_visit IS NOT INITIAL AND
          ( ls_ind_visit-doc_visit_id <> ls_prev_visit-doc_visit_id OR
            ls_ind_visit-sdate <> ls_prev_visit-sdate ).

          IF lv_vis_qty > 0.
            lv_doc_id = CONV zdoctoruid( ls_prev_visit-doc_visit_id ).
            lv_doc_nm = CONV string( ls_prev_visit-doc_name ).
            lv_dept   = CONV string( ls_prev_visit-doctype ).

            fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).
            lv_dept_desc = get_dept_desc( lv_dept ).

            DATA(lv_vis_perc_act) = get_visit_percentage(
               iv_doctorid = lv_doc_id
               iv_payer    = ls_adm-payer
               iv_payerid  = ls_adm-payerid
               iv_typecase = ls_adm-adm_status
               iv_dept     = lv_dept
               iv_is_ipd   = abap_true ).

            lv_vis_gross = ( lv_vis_amt * lv_vis_perc_act / 100 ).

            TRY.
                APPEND VALUE #(
                   client      = sy-mandt
                   uuid        = cl_system_uuid=>create_uuid_x16_static( )
                   servicetype = 'IPD'
                   accodate    = ls_prev_visit-sdate
                   billno      = ls_prev_visit-adm_id
                   admid       = ls_prev_visit-adm_id
                   admdate     = ls_adm-eff_date
                   disdate     = ls_dis-zdate
                   patientid   = ls_prev_visit-patient_id
                   patientname = ls_adm-full_name
                   payername   = ls_adm-payeruhid
                   doctorid    = lv_doc_id
                   doctorname = to_upper(  ls_prev_visit-doc_name )
                   doctordept  = lv_dept_desc
                   packageamt  = 0
                   docqty      = lv_vis_qty
                   billcharge  = lv_vis_amt
                   grossamt    = lv_vis_gross
                   tds         = lv_vis_gross * '0.10'
                   netamt      = lv_vis_gross * '0.90'
                   zcreatedat  = lv_ts
                ) TO doc_accounting.
              CATCH cx_uuid_error.
            ENDTRY.
          ENDIF.
          CLEAR: lv_vis_qty, lv_vis_amt.
        ENDIF.

        lv_vis_qty = lv_vis_qty + 1.
        lv_vis_amt = lv_vis_amt + ls_ind_visit-charge.
        ls_prev_visit = ls_ind_visit.
      ENDLOOP.

      " Last Visit
      IF lv_vis_qty > 0.
        lv_doc_id = CONV zdoctoruid( ls_prev_visit-doc_visit_id ).
        lv_doc_nm = CONV string( ls_prev_visit-doc_name ).
        lv_dept   = CONV string( ls_prev_visit-doctype ).
        fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).
        lv_dept_desc = get_dept_desc( lv_dept ).

        lv_vis_perc_act = get_visit_percentage(
           iv_doctorid = lv_doc_id
           iv_payer    = ls_adm-payer
           iv_payerid  = ls_adm-payerid
           iv_typecase = ls_adm-adm_status
           iv_dept     = lv_dept
           iv_is_ipd   = abap_true ).

        lv_vis_gross = ( lv_vis_amt * lv_vis_perc_act / 100 ).
        TRY.
            APPEND VALUE #(
               client      = sy-mandt
               uuid        = cl_system_uuid=>create_uuid_x16_static( )
               servicetype = 'IPD'
               accodate    = ls_prev_visit-sdate
               billno      = ls_prev_visit-adm_id
               admid       = ls_prev_visit-adm_id
               admdate     = ls_adm-eff_date
               disdate     = ls_dis-zdate
               patientid   = ls_prev_visit-patient_id
               patientname = ls_adm-full_name
               payername   = ls_adm-payeruhid
               doctorid    = lv_doc_id
               doctorname = to_upper(  ls_prev_visit-doc_name )
               doctordept  = lv_dept_desc
               packageamt  = 0
               docqty      = lv_vis_qty
               billcharge  = lv_vis_amt
               grossamt    = lv_vis_gross
               tds         = lv_vis_gross * '0.10'
               netamt      = lv_vis_gross * '0.90'
               zcreatedat  = lv_ts
            ) TO doc_accounting.
          CATCH cx_uuid_error.
        ENDTRY.
      ENDIF.

      " ==============================================================================
      " 3. ACTUAL SURGERIES (Only if OUTSIDE Package Dates OR Excluded from Package)
      " ==============================================================================
      LOOP AT lt_surg_hd INTO DATA(ls_surg) WHERE admid = ls_adm-adm_id.

        " --- LOGIC CHANGE START ---
        " Determine if this surgery is covered by a package (Date Match + Not Excluded)
        DATA(lv_surg_in_pack) = abap_false.

        LOOP AT lt_adm_packs INTO DATA(ls_pkg_s).
          IF ls_surg-sydate BETWEEN ls_pkg_s-validfrom AND ls_pkg_s-validto.
            " 1. Assume it is covered because it is in date range
            lv_is_covered = abap_true.

            " 2. Check if 'OPERATION CHARGES' is explicitly EXCLUDED
            LOOP AT lt_excl_billhead INTO DATA(ls_bh_s)
               WHERE adm_id = ls_adm-adm_id
                 AND admpack = ls_pkg_s-admpack
                 AND bill_head = 'OPERATION CHARGES'.
              " It is excluded, so it is NOT covered by package. Pay Actuals.
              lv_is_covered = abap_false.
            ENDLOOP.

            " If we found a package that definitely covers it, stop looking.
            IF lv_is_covered = abap_true.
              lv_surg_in_pack = abap_true.
              EXIT.
            ENDIF.
          ENDIF.
        ENDLOOP.

        " If covered by package (Included), SKIP (Paid in Section 1).
        " If Not in package OR Excluded, PROCESS (Pay Actuals).
        IF lv_surg_in_pack = abap_true. CONTINUE. ENDIF.
        " --- LOGIC CHANGE END ---

        LOOP AT lt_surg_roles INTO DATA(ls_srole) WHERE admid = ls_surg-admid AND patientid = ls_surg-patientid AND sydate = ls_surg-sydate.
          CLEAR : lv_doc_nm, lv_doc_id, lv_dept, lv_dept_desc.
          lv_doc_nm = ls_srole-hosdoc.
          fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).
          lv_dept_desc = get_dept_desc( lv_dept ).
          SHIFT lv_doc_id LEFT DELETING LEADING '0'.

          " Calculate percentage from Surgery Role Play Amount (ls_srole-fees)
          DATA(lv_act_surg_gross) = get_surgery_share(
             iv_doctorid = lv_doc_id
             iv_payer    = ls_adm-payer
             iv_payerid  = ls_adm-payerid
             iv_typecase = ls_adm-adm_status
             iv_surgtype = ls_surg-typeof
             iv_role     = ls_srole-rolepl
             iv_base_amt = ls_srole-fees ). " <--- This uses actual Role Play Amount

          TRY.
              APPEND VALUE #(
                client      = sy-mandt
                uuid        = cl_system_uuid=>create_uuid_x16_static( )
                servicetype = 'IPD'
                accodate    = ls_surg-sydate
                billno      = ls_surg-admid
                admid       = ls_surg-admid
                admdate     = ls_adm-eff_date
                disdate     = ls_dis-zdate
                patientid   = ls_surg-patientid
                patientname = ls_adm-full_name
                payername   = ls_adm-payeruhid
                doctorid    = lv_doc_id
                doctorname  = to_upper( ls_srole-hosdoc )
                doctordept  = lv_dept_desc
                ipdprocedure = ls_surg-des
                roleplay    = ls_srole-rolepl
                roleplayqty = 1
                roleplayamt = ls_srole-fees
                packageamt  = 0
                billcharge  = ls_srole-fees
                grossamt    = lv_act_surg_gross
                tds         = lv_act_surg_gross * '0.10'
                netamt      = lv_act_surg_gross * '0.90'
                zcreatedat  = lv_ts
              ) TO doc_accounting.
            CATCH cx_uuid_error.
          ENDTRY.

        ENDLOOP.
      ENDLOOP.

      " --- IPD Services (Physio) - Same logic ---
      LOOP AT lt_spr_items INTO DATA(ls_spr) WHERE adm_id = ls_adm-adm_id.
        DATA(lv_spr_covered) = abap_false.
        DATA(lv_pkg_val_spr) = VALUE zamount( ).

        LOOP AT lt_adm_packs INTO DATA(ls_pkg_sp).
          IF ls_spr-zdate BETWEEN ls_pkg_sp-validfrom AND ls_pkg_sp-validto.
            lv_spr_covered = abap_true.
            lv_pkg_val_spr = ls_pkg_sp-pack_amount.
            " Keep existing logic: If excluded specifically, we might pay.
            " But per new req, if package exists, we stick to package payout?
            " Assuming Physio follows standard exclusion rules or Package inclusion.
            " For safety, let's stick to your previous working logic for Physio:
            LOOP AT lt_excl_billhead INTO DATA(ls_bh_sp)
               WHERE adm_id = ls_adm-adm_id AND admpack = ls_pkg_sp-admpack AND ( bill_head = 'INVESTIGATIONS' OR bill_head = 'PHYSIOTHERAPY' ).
              lv_spr_covered = abap_false.
            ENDLOOP.
          ENDIF.
        ENDLOOP.

        IF lv_spr_covered = abap_false.
          lv_doc_id = CONV zdoctoruid( ls_spr-doctorid ).
          lv_doc_nm = CONV string( ls_spr-doctorname ).
          lv_dept   = 'PHYSIO'.
          fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).

          DATA(lv_spr_fixed) = get_doctor_share_fixed(
            iv_doctorid = lv_doc_id
            iv_payer    = ls_adm-payer
            iv_payerid  = ls_adm-payerid
            iv_typecase = ls_adm-adm_status
            iv_dept     = 'PHYSIO'
            iv_is_ipd   = abap_true ).

          lv_bill_chg = ( ls_spr-charge * ls_spr-zqty ).
          lv_gross_spr = COND zamount( WHEN lv_spr_fixed > 0 THEN lv_spr_fixed ELSE lv_bill_chg ).

          TRY.
              APPEND VALUE #(
                client      = sy-mandt
                uuid        = cl_system_uuid=>create_uuid_x16_static( )
                servicetype = 'IPD'
                accodate    = ls_spr-zdate
                billno      = ls_spr-sprno
                admid       = ls_spr-adm_id
                admdate     = ls_adm-eff_date
                disdate     = ls_dis-zdate
                patientid   = ls_spr-patientid
                patientname = ls_adm-full_name
                payername   = ls_adm-payeruhid
                doctorid    = lv_doc_id
                doctorname = to_upper(  ls_spr-doctorname )
                ipdprocedure = ls_spr-sarvpackage
                packageamt  = lv_pkg_val_spr
                docqty      = 1
                billcharge  = lv_bill_chg
                grossamt    = lv_gross_spr
                tds         = lv_gross_spr * '0.10'
                netamt      = lv_gross_spr * '0.90'
                zcreatedat  = lv_ts
              ) TO doc_accounting.
            CATCH cx_uuid_error.
          ENDTRY.
        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.


  METHOD doc_account_handler.
    IF opdflag = abap_true.
      process_opd(
        EXPORTING fromdate = fromdate
                  todate   = todate
        CHANGING  doc_accounting = doc_accounting ).

      process_opd_packages(
        EXPORTING fromdate = fromdate
                  todate   = todate
        CHANGING  doc_accounting = doc_accounting ).
    ENDIF.
    IF ipdflag = abap_true.
      process_ipd(
        EXPORTING fromdate = fromdate
                  todate   = todate
        CHANGING  doc_accounting = doc_accounting ).
    ENDIF.
  ENDMETHOD.


  METHOD process_opd_packages.
    DATA lv_ts TYPE timestampl.
    GET TIME STAMP FIELD lv_ts.

    SELECT * FROM zservices
      WHERE book_dt BETWEEN @fromdate AND @todate
        AND refundstatus IS INITIAL
        AND sermatnr IS NOT INITIAL
      INTO TABLE @DATA(lt_opd_service).

    IF lt_opd_service IS INITIAL. RETURN. ENDIF.

    SELECT * FROM zopd_pack_hd INTO TABLE @DATA(lt_opd_packmat).
    IF lt_opd_packmat IS INITIAL. RETURN. ENDIF.

    SELECT opd_bill, payer, payeruhid, typeofcase, zdate, patient_id, pat_name, payername, ext_doctor, int_doctor
      FROM zopd_bill
      FOR ALL ENTRIES IN @lt_opd_service
      WHERE opd_bill = @lt_opd_service-opd_id
      INTO TABLE @DATA(lt_opd_bills).

    LOOP AT lt_opd_service INTO DATA(ls_service).
      LOOP AT lt_opd_packmat INTO DATA(ls_pack) WHERE material = ls_service-sermatnr.

        READ TABLE lt_opd_bills INTO DATA(ls_bill) WITH KEY opd_bill = ls_service-opd_id.
        IF sy-subrc <> 0. CONTINUE. ENDIF.

        DATA: lv_doc_id   TYPE zdoctoruid,
              lv_doc_name TYPE string,
              lv_dept     TYPE string,
              lv_charge   TYPE zamount,
              lv_gross    TYPE zamount.

        IF ls_bill-typeofcase = 'Private' OR ls_bill-typeofcase = 'PRIVATE'.
          IF ls_bill-typeofcase = 'Private'.
            lv_dept = 'REF'.
            IF ls_bill-ext_doctor IS INITIAL AND ls_bill-int_doctor IS NOT INITIAL.
              lv_doc_name = ls_bill-int_doctor.
              SELECT SINGLE doctorid FROM zvh_ext_doc WHERE doctorname = @ls_bill-int_doctor INTO @lv_doc_id.
            ELSEIF ls_bill-ext_doctor IS NOT INITIAL.
              lv_doc_name = ls_bill-ext_doctor.
              SELECT SINGLE doctorid FROM zvh_hospital_doc WHERE doctorname = @ls_bill-ext_doctor INTO @lv_doc_id.
            ENDIF.
          ELSE.
            lv_dept = ls_pack-department.
            lv_doc_id   = ls_service-doctorid.
            lv_doc_name = ls_service-doctorname.
          ENDIF.
        ELSE.
          lv_dept     = ls_pack-department.
          lv_doc_id   = ls_service-doctorid.
          lv_doc_name = ls_service-doctorname.
        ENDIF.

        fix_doctor_details( EXPORTING iv_name_in = lv_doc_name CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).

        IF ls_pack-docfee_appl = abap_false. CONTINUE. ENDIF.

        CLEAR: lv_charge, lv_gross.

        IF lv_dept = 'REF'.
          SELECT SINGLE reference, referal_fix_rate FROM zdoc_acco_opd
            WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid = @ls_bill-payeruhid AND typecase = @ls_bill-typeofcase
            INTO @DATA(ls_ref).
          IF sy-subrc <> 0.
            SELECT SINGLE reference, referal_fix_rate FROM zdoc_acco_opd
              WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid IS INITIAL AND typecase = @ls_bill-typeofcase
              INTO @ls_ref.
          ENDIF.
          IF ls_ref-referal_fix_rate IS NOT INITIAL.
            lv_charge = ls_ref-referal_fix_rate.
          ELSEIF ls_ref-reference IS NOT INITIAL.
            lv_charge = ( ls_service-amount * ls_ref-reference / 100 ).
          ENDIF.

        ELSEIF lv_dept = 'RADIAT'.
          SELECT SINGLE radiation, radiation_fix FROM zdoc_acco_opd
            WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid = @ls_bill-payeruhid AND typecase = @ls_bill-typeofcase
            INTO @DATA(ls_rad).
          IF sy-subrc <> 0.
            SELECT SINGLE radiation, radiation_fix FROM zdoc_acco_opd
              WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid IS INITIAL AND typecase = @ls_bill-typeofcase
              INTO @ls_rad.
          ENDIF.
          IF ls_rad-radiation_fix IS NOT INITIAL.
            lv_charge = ls_rad-radiation_fix.
          ELSEIF ls_rad-radiation IS NOT INITIAL.
            lv_charge = ( ls_service-amount * ls_rad-radiation / 100 ).
          ENDIF.

        ELSEIF lv_dept = 'CHEMO'.
          SELECT SINGLE chemo FROM zdoc_acco_opd
            WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid = @ls_bill-payeruhid AND typecase = @ls_bill-typeofcase
            INTO @DATA(lv_chemo).
          IF sy-subrc <> 0.
            SELECT SINGLE chemo FROM zdoc_acco_opd
             WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid IS INITIAL AND typecase = @ls_bill-typeofcase
             INTO @lv_chemo.
          ENDIF.
          lv_charge = lv_chemo.

        ELSEIF lv_dept = 'PETCT'.
          SELECT SINGLE pet_chrg_pat FROM zdoc_acco_opd
            WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid = @ls_bill-payeruhid AND typecase = @ls_bill-typeofcase
            INTO @DATA(lv_pet).
          IF sy-subrc <> 0.
            SELECT SINGLE pet_chrg_pat FROM zdoc_acco_opd
             WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid IS INITIAL AND typecase = @ls_bill-typeofcase
             INTO @lv_pet.
          ENDIF.
          lv_charge = lv_pet.

        ELSEIF lv_dept = 'BLDCLI'.
          SELECT SINGLE bladdercl FROM zdoc_acco_opd
            WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid = @ls_bill-payeruhid AND typecase = @ls_bill-typeofcase
            INTO @DATA(lv_blad).
          IF sy-subrc <> 0.
            SELECT SINGLE bladdercl FROM zdoc_acco_opd
             WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid IS INITIAL AND typecase = @ls_bill-typeofcase
             INTO @lv_blad.
          ENDIF.
          lv_charge = lv_blad.

        ELSEIF lv_dept = 'PHYSIO'.
          SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd
            WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid = @ls_bill-payeruhid AND typecase = @ls_bill-typeofcase
            INTO @DATA(lv_phys).
          IF sy-subrc <> 0.
            SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd
             WHERE doctorid = @lv_doc_id AND payercat = @ls_bill-payer AND payerid IS INITIAL AND typecase = @ls_bill-typeofcase
             INTO @lv_phys.
          ENDIF.
          lv_charge = lv_phys.
        ENDIF.

        IF lv_charge IS NOT INITIAL.
          lv_gross = lv_charge.
          TRY.
              APPEND VALUE #(
                client      = sy-mandt
                uuid        = cl_system_uuid=>create_uuid_x16_static( )
                servicetype = 'OPD'
                accodate    = ls_bill-zdate
                billno      = ls_bill-opd_bill
                patientid   = ls_bill-patient_id
                patientname = ls_bill-pat_name
                payername   = ls_bill-payername
                doctorid    = lv_doc_id
                doctorname = to_upper(  lv_doc_name )
                packageamt  = ls_service-amount
                opdprocedure = ls_pack-materialdes
                docqty      = 1
                billcharge  = lv_charge
                grossamt    = lv_gross
                tds         = lv_gross * '0.10'
                netamt      = lv_gross * '0.90'
                zcreatedat  = lv_ts
              ) TO doc_accounting.
            CATCH cx_uuid_error.
          ENDTRY.
        ENDIF.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_dept_desc.
    IF strlen( iv_doctype ) > 6.
      rv_desc = iv_doctype.
      RETURN.
    ENDIF.
    SELECT SINGLE description FROM ztb039 WHERE type = @iv_doctype INTO @rv_desc.
    IF sy-subrc <> 0. rv_desc = iv_doctype. ENDIF.
  ENDMETHOD.


  METHOD process_opd.
    DATA lv_ts TYPE timestampl.
    GET TIME STAMP FIELD lv_ts.

    SELECT * FROM zclinic_book
      WHERE book_date BETWEEN @fromdate AND @todate
        AND refundstatus IS INITIAL
        AND canceldate   IS INITIAL
      ORDER BY opd_id, doctorid, book_date
      INTO TABLE @DATA(lt_clinic_book).

    IF lt_clinic_book IS NOT INITIAL.
      SELECT opd_bill, payer, payeruhid, typeofcase, patient_id, pat_name, payername
         FROM zopd_bill
         FOR ALL ENTRIES IN @lt_clinic_book
         WHERE opd_bill = @lt_clinic_book-opd_id
         INTO TABLE @DATA(lt_opd_bills).
    ENDIF.

    DATA: ls_prev_book LIKE LINE OF lt_clinic_book.
    DATA: lv_agg_qty TYPE zquanty,
          lv_agg_amt TYPE zamount.
    DATA: lv_net   TYPE zamount,
          lv_gross TYPE zamount,
          lv_tds   TYPE zamount.
    CLEAR: ls_prev_book, lv_agg_qty, lv_agg_amt.

    LOOP AT lt_clinic_book INTO DATA(ls_book).
      IF ls_prev_book IS NOT INITIAL AND
         ( ls_book-opd_id <> ls_prev_book-opd_id OR
           ls_book-doctorid <> ls_prev_book-doctorid OR
           ls_book-book_date <> ls_prev_book-book_date ).

        DATA(ls_bill) = VALUE #( lt_opd_bills[ opd_bill = ls_prev_book-opd_id ] OPTIONAL ).
        DATA(lv_doc_id) = CONV zdoctoruid( ls_prev_book-doctorid ).
        DATA(lv_doc_nm) = CONV string(  ls_prev_book-docname ).
        DATA(lv_dept)   = CONV string( ls_prev_book-spec ).

        fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).
        DATA(lv_dept_desc) = get_dept_desc( lv_dept ).

        DATA(lv_perc) = get_visit_percentage(
            iv_doctorid = lv_doc_id
            iv_payer    = ls_prev_book-payer
            iv_payerid  = ls_prev_book-payeruhid
            iv_typecase = ls_bill-typeofcase
            iv_dept     = lv_dept
            iv_is_ipd   = abap_false ).

        DATA(lv_bill_charge) = lv_agg_amt.
        lv_gross       = ( lv_bill_charge * lv_perc / 100 ).

        TRY.
            APPEND VALUE #(
              client      = sy-mandt
              uuid        = cl_system_uuid=>create_uuid_x16_static( )
              servicetype = 'OPD'
              accodate    = ls_prev_book-book_date
              billno      = ls_prev_book-opd_id
              patientid   = ls_bill-patient_id
              patientname = ls_bill-pat_name
              payername   = ls_bill-payername
              doctorid    = lv_doc_id
              doctorname  =  to_upper(   ls_prev_book-docname )
              doctordept  = lv_dept_desc
              packageamt  = 0
              docqty      = lv_agg_qty
              billcharge  = lv_bill_charge
              grossamt    = lv_gross
              tds         = lv_gross * '0.10'
              netamt      = lv_gross * '0.90'
              zcreatedat  = lv_ts
            ) TO doc_accounting.
          CATCH cx_uuid_error.
        ENDTRY.
        CLEAR: lv_agg_qty, lv_agg_amt.
      ENDIF.

      lv_agg_qty = lv_agg_qty + 1.
      lv_agg_amt = lv_agg_amt + ls_book-amount.
      ls_prev_book = ls_book.
    ENDLOOP.

    IF ls_prev_book IS NOT INITIAL.
      ls_bill = VALUE #( lt_opd_bills[ opd_bill = ls_prev_book-opd_id ] OPTIONAL ).
      lv_doc_id = CONV zdoctoruid( ls_prev_book-doctorid ).
      lv_doc_nm = CONV string( ls_prev_book-docname ).
      lv_dept   = CONV string( ls_prev_book-spec ).
      fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).
      lv_dept_desc = get_dept_desc( lv_dept ).

      lv_perc = get_visit_percentage(
          iv_doctorid = lv_doc_id
          iv_payer    = ls_prev_book-payer
          iv_payerid  = ls_prev_book-payeruhid
          iv_typecase = ls_bill-typeofcase
          iv_dept     = lv_dept
          iv_is_ipd   = abap_false ).

      lv_bill_charge = lv_agg_amt.
      lv_gross       = ( lv_bill_charge * lv_perc / 100 ).

      TRY.
          APPEND VALUE #(
            client      = sy-mandt
            uuid        = cl_system_uuid=>create_uuid_x16_static( )
            servicetype = 'OPD'
            accodate    = ls_prev_book-book_date
            billno      = ls_prev_book-opd_id
            patientid   = ls_bill-patient_id
            patientname = ls_bill-pat_name
            payername   = ls_bill-payername
            doctorid    = lv_doc_id
            doctorname = to_upper(  ls_prev_book-docname )
            doctordept  = lv_dept_desc
            packageamt  = 0
            docqty      = lv_agg_qty
            billcharge  = lv_bill_charge
            grossamt    = lv_gross
            tds         = lv_gross * '0.10'
            netamt      = lv_gross * '0.90'
            zcreatedat  = lv_ts
          ) TO doc_accounting.
        CATCH cx_uuid_error.
      ENDTRY.
    ENDIF.

    " --- Services (Physio) ---
    SELECT * FROM zservices
      WHERE book_dt BETWEEN @fromdate AND @todate
        AND refundstatus IS INITIAL
        AND sermatnr = '140002056'
      INTO TABLE @DATA(lt_services).

    IF lt_services IS NOT INITIAL.
      SELECT opd_bill, payer, payeruhid, typeofcase, patient_id, pat_name, payername
        FROM zopd_bill
        FOR ALL ENTRIES IN @lt_services
        WHERE opd_bill = @lt_services-opd_id
        INTO TABLE @lt_opd_bills.
    ENDIF.

    LOOP AT lt_services INTO DATA(ls_srv).
      READ TABLE lt_opd_bills INTO ls_bill WITH KEY opd_bill = ls_srv-opd_id.

      lv_doc_id   = ls_srv-doctorid.
      lv_doc_nm   = ls_srv-doctorname.
      lv_dept     = 'PHYSIO'.
      fix_doctor_details( EXPORTING iv_name_in = lv_doc_nm CHANGING cv_doctor_id = lv_doc_id cv_department = lv_dept ).

      DATA(lv_fix_rate) = get_doctor_share_fixed(
         iv_doctorid = lv_doc_id
         iv_payer    = ls_srv-payer
         iv_payerid  = ls_srv-payeruhid
         iv_typecase = ls_bill-typeofcase
         iv_dept     = 'PHYSIO'
         iv_is_ipd   = abap_false ).

      lv_bill_charge = ls_srv-amount.

      IF lv_fix_rate > 0.
        lv_gross = lv_fix_rate.
      ELSE.
        lv_gross = lv_bill_charge.
      ENDIF.

      lv_tds = lv_gross * '0.10'.
      lv_net = lv_gross * '0.90'.

      TRY.
          APPEND VALUE #(
            client      = sy-mandt
            uuid        = cl_system_uuid=>create_uuid_x16_static( )
            servicetype = 'OPD'
            accodate    = ls_srv-book_dt
            billno      = ls_srv-opd_id
            patientid   = ls_srv-patient_id
            payername   = ls_bill-payername
            doctorid    = lv_doc_id
            doctorname = to_upper(  ls_srv-doctorname )
            opdprocedure = ls_srv-ser_pack
            packageamt  = 0
            docqty      = 1
            billcharge  = lv_bill_charge
            grossamt    = lv_gross
            tds         = lv_tds
            netamt      = lv_net
            zcreatedat  = lv_ts
          ) TO doc_accounting.
        CATCH cx_uuid_error.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.


  METHOD fix_doctor_details.
    " ==============================================================================
    "  HELPER: Fix Missing Doctor ID / Dept
    " ==============================================================================
    DATA lv_mask TYPE zdoctoruid VALUE '0'.
    IF cv_doctor_id IS INITIAL AND iv_name_in IS NOT INITIAL.
      SELECT SINGLE doctorid, doctortype
        FROM zvh_ext_hos_doc
        WHERE upper( doctorname ) = @iv_name_in
        INTO (@cv_doctor_id, @DATA(lv_fetched_dept)).
      IF cv_department IS INITIAL.
        cv_department = lv_fetched_dept.
      ENDIF.
    ENDIF.
    IF cv_department IS INITIAL AND cv_doctor_id IS NOT INITIAL.
      SELECT SINGLE doctortype
        FROM zvh_ext_hos_doc
        WHERE doctorid = @cv_doctor_id
        INTO @cv_department.
      IF cv_department IS INITIAL.
        CONCATENATE '0' cv_doctor_id INTO DATA(cv_doctor_id1).
        SELECT SINGLE doctortype
        FROM zvh_ext_hos_doc
        WHERE doctorid = @cv_doctor_id1
        INTO @cv_department.
      ENDIF.
      SHIFT cv_doctor_id LEFT DELETING LEADING '0'.
    ENDIF.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
*    DATA(lt_result) = doc_account_handler( fromdate = '20260113' todate = '20260113' ).
*    out->write( lt_result ).
  ENDMETHOD.


  METHOD get_surgery_share.
    DATA ls_setup TYPE zdoc_acco_ipd.
    SELECT SINGLE * FROM zdoc_acco_ipd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid AND role = @iv_role INTO @ls_setup.
    IF sy-subrc <> 0. SELECT SINGLE * FROM zdoc_acco_ipd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL AND role = @iv_role INTO @ls_setup. ENDIF.

    CASE iv_surgtype.
      WHEN 'CAG'.     rv_gross = ( iv_base_amt * ls_setup-cag / 100 ).
      WHEN 'CABG'.    rv_gross = ( iv_base_amt * ls_setup-cbg / 100 ).
      WHEN 'OPEN'.    rv_gross = ( iv_base_amt * ls_setup-open_ot / 100 ).
      WHEN 'RADIA'.
        IF ls_setup-radiation_fix IS NOT INITIAL.
          rv_gross = ls_setup-radiation_fix.
        ELSE.
          rv_gross = ( iv_base_amt * ls_setup-radiation / 100 ).
        ENDIF.

      WHEN 'PTCASS'.  rv_gross = ls_setup-ptca_ss.
      WHEN 'PTCADS'.  rv_gross = ls_setup-ptca_ds.
      WHEN 'PTCATS'.  rv_gross = ls_setup-ptca_ts.
      WHEN 'CHEMO'.   rv_gross = ls_setup-chemo.
      WHEN 'KIDBIO'.  rv_gross = ls_setup-kidneybio.
      WHEN 'RETUX'.   rv_gross = ls_setup-retuximab.
      WHEN 'NEPURO'.  rv_gross = ls_setup-nephrouro.
      WHEN 'PPMDDR'.  rv_gross = ls_setup-ppm_dddr.
      WHEN 'DCMRIC'.  rv_gross = ls_setup-dc_mri_icd.
      WHEN 'CRTPMR'.  rv_gross = ls_setup-crt_p_mri.
      WHEN 'CRTDMR'.  rv_gross = ls_setup-crt_d_mri.
      WHEN 'PUVFUL'.  rv_gross = ls_setup-puv_fulguration.
      WHEN 'PYEOPEN'. rv_gross = ls_setup-pyeloplastyopen.
      WHEN 'PYELAP'.  rv_gross = ls_setup-pyeloplastylap.
      WHEN 'PDCAINJ'. rv_gross = ls_setup-pd_cath_inj.
      WHEN 'PHIMIS'.  rv_gross = ls_setup-phimisis_gr_a.
      WHEN 'HERGRB'.  rv_gross = ls_setup-hernia_gr_b.
      WHEN 'HERGRC'.  rv_gross = ls_setup-hernia_gr_c.
      WHEN 'UDTUNI'.  rv_gross = ls_setup-udt_uni_open.
      WHEN 'UDTBIL'.  rv_gross = ls_setup-udt_bil_open.
      WHEN 'OVERGD'.  rv_gross = ls_setup-overidop_gr_d.
      WHEN 'APPEND'.  rv_gross = ls_setup-appendix_gr_c.
      WHEN 'CHOLEC'.  rv_gross = ls_setup-cholecyst_gr_c.

      WHEN OTHERS.
        rv_gross = ( iv_base_amt * ls_setup-general_per / 100 ).
    ENDCASE.

  ENDMETHOD.


  METHOD get_visit_percentage.
    DATA ls_setup TYPE zdoc_acco_ipd.
    IF iv_is_ipd = abap_true.
      SELECT SINGLE * FROM zdoc_acco_ipd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid INTO @ls_setup.
      IF sy-subrc <> 0.
        SELECT SINGLE * FROM zdoc_acco_ipd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL INTO @ls_setup.
      ENDIF.
      DATA(lv_dept_upper) = to_upper( iv_dept ).
      IF lv_dept_upper = 'CARD'.
        rv_perc = ls_setup-cardiology.
      ELSEIF lv_dept_upper CS 'PAE'.
        rv_perc = ls_setup-padeatrict.
      ELSEIF lv_dept_upper CS 'HEMA' OR lv_dept_upper CS 'HHEO'.
        rv_perc = ls_setup-hematologist.
      ELSE.
        rv_perc = ls_setup-general_per.
      ENDIF.
      IF rv_perc IS INITIAL AND lv_dept_upper NE 'GENERAL'.
        rv_perc = ls_setup-general_per.
      ENDIF.
    ELSE.
      SELECT SINGLE * FROM zdoc_acco_opd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid = @iv_payerid INTO CORRESPONDING FIELDS OF @ls_setup.
      IF sy-subrc <> 0.
        SELECT SINGLE * FROM zdoc_acco_opd WHERE doctorid = @iv_doctorid AND payercat = @iv_payer AND payerid IS INITIAL INTO CORRESPONDING FIELDS OF @ls_setup.
      ENDIF.
      lv_dept_upper = to_upper( iv_dept ).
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
    ENDIF.

  ENDMETHOD.


  METHOD get_doctor_share_fixed.
    rv_amt = 0.
    IF iv_is_ipd = abap_false.
      IF iv_dept = 'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd
        WHERE doctorid = @iv_doctorid
        AND payercat = @iv_payer
        AND payerid = @iv_payerid INTO @rv_amt.
      ENDIF.
      IF rv_amt IS INITIAL AND iv_dept = 'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_opd
        WHERE doctorid = @iv_doctorid
        AND payercat = @iv_payer AND payerid IS INITIAL
        INTO @rv_amt.
      ENDIF.
    ELSE.
      IF iv_dept = 'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_ipd
        WHERE doctorid = @iv_doctorid
        AND payercat = @iv_payer
        AND payerid = @iv_payerid
        INTO @rv_amt.
      ENDIF.
      IF rv_amt IS INITIAL AND iv_dept = 'PHYSIO'.
        SELECT SINGLE pshysiotherapy FROM zdoc_acco_ipd
        WHERE doctorid = @iv_doctorid
        AND payercat = @iv_payer
        AND payerid IS INITIAL INTO @rv_amt.
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

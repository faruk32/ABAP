CLASS zcl_standard_api_ipd DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE yipd_posting_bill_scom=>tys_a_debit_memo_request_type AS header.

    TYPES: END OF ty_s_deep_create.
    TYPES: BEGIN OF ty_salesorder,
             ev_salesorder TYPE ty_s_deep_create-debit_memo_request,
             ev_error      TYPE  string,

           END OF ty_salesorder.

    TYPES: tt_salesorder TYPE STANDARD TABLE OF ty_salesorder WITH DEFAULT KEY.
    INTERFACES if_oo_adt_classrun .
    " Main method to be called from your custom app
    METHODS: process_ipd_sales_order
      IMPORTING
                iv_patient_id         TYPE zpatient_id
                iv_adm_id             TYPE zadm_id
      EXPORTING
                lx_error              TYPE string
      RETURNING VALUE(ipd_salesorder) TYPE vbeln.


  PRIVATE SECTION.
    TYPES: BEGIN OF ty_daily_charge,
             material TYPE matnr,
             rate     TYPE zamount,
             disc     TYPE zdiscount,
             qty      TYPE zquanty,
             cgst     TYPE zdiscount,
             sgst     TYPE zdiscount,
             mattype  TYPE mtart,
           END OF ty_daily_charge.

    TYPES: tt_daily_charges TYPE STANDARD TABLE OF ty_daily_charge WITH DEFAULT KEY.
ENDCLASS.



CLASS ZCL_STANDARD_API_IPD IMPLEMENTATION.


  METHOD process_ipd_sales_order.
    " --------------------------------------------------------------------------------------------------------------------------------------
    " DATA DECLARATIONS (Ensure these are at the top of your method)
    " ---------------------------------------------------------------------------------------------------------------------------------------
    TYPES: BEGIN OF ty_mat_item,
             zpatient_id TYPE zpatient_id,
             adm_id      TYPE zadm_id,
             billdate    TYPE zdate,
             itm_no      TYPE zitem_no,
             drug_batch  TYPE matnr,
             drug_des    TYPE maktx,
             matkl       TYPE zmolecule,
             batch       TYPE c LENGTH 10,
             exp_dt      TYPE zdate,
             zrate       TYPE zamount,
             zqty        TYPE i,
             zdisc_per   TYPE zquanty,
             zdisc_amt   TYPE zamount,
             znet_amt    TYPE zamount,
           END OF ty_mat_item.
    TYPES: BEGIN OF ty_bed_charge,
             beddate  TYPE zdate,
             material TYPE matnr,
             matdes   TYPE maktx,
             rate     TYPE zamount,
             disc     TYPE zdiscount,
             qty      TYPE zquanty,
           END OF ty_bed_charge.
    TYPES: tt_bed_charge TYPE STANDARD TABLE OF ty_bed_charge WITH DEFAULT KEY.
    TYPES: BEGIN OF ty_billhead,
             billhead TYPE zbillhead,
             fromdate TYPE zdate,
             todate   TYPE zdate,
           END OF ty_billhead.

    TYPES: BEGIN OF ty_subbillhead,
             subbillhead TYPE zbill_subhead,
             fromdate    TYPE zdate,
             todate      TYPE zdate,
           END OF ty_subbillhead.

    TYPES: BEGIN OF ty_packitem,
             material TYPE matnr,
             matdes   TYPE maktx,
             date     TYPE zdate,
           END OF ty_packitem.

    CONSTANTS: currency                  TYPE c LENGTH 3 VALUE 'INR',
               condition_type_zpr0       TYPE c LENGTH 4 VALUE 'ZPR0',
               condition_type_zk07       TYPE c LENGTH 4 VALUE 'ZK07',
               condition_type_josg       TYPE c LENGTH 4 VALUE 'JOSG',
               pricing_procedure_step_70 TYPE c LENGTH 2 VALUE '70',
               condition_type_jocg       TYPE c LENGTH 4 VALUE 'JOCG',
               pricing_procedure_step_60 TYPE c LENGTH 2 VALUE '60',
               pricing_procedure_step_10 TYPE c LENGTH 2 VALUE '10',
               cond_quant_unit           TYPE c LENGTH 2 VALUE 'EA',
               pricing_procedure_step_30 TYPE c LENGTH 2 VALUE '30',
               plant_kl01                TYPE c LENGTH 4 VALUE 'KL01',
               plant_sl01                TYPE c LENGTH 4 VALUE 'SL01'.
    DATA: lt_service_items    TYPE STANDARD TABLE OF zipd_spr_item,
          lt_pharmacy_mat     TYPE STANDARD TABLE OF zphr_drug_itm,
          lt_pharmacy_items   TYPE STANDARD TABLE OF ty_mat_item,
          ev_error            TYPE  string,
          ls_pharmacy_items   LIKE LINE OF lt_pharmacy_items,
          lt_pharmacy_hd      TYPE STANDARD TABLE OF zpharmacy_bill,
          lt_docs             TYPE STANDARD TABLE OF zipd_doc_item,
          lv_doc_matnr        TYPE matnr,
          lt_surg_drug        TYPE STANDARD TABLE OF  zipd_surg_drug_i,
          lt_surg_mat         TYPE STANDARD TABLE OF zipd_surg_mate_i,
          lt_surg_role        TYPE STANDARD TABLE OF zipd_surg_role_i,
          lv_ot_theatre       TYPE zamount,
          lv_theatre          TYPE zamount,
          lt_excl_head        TYPE STANDARD TABLE OF zipd_adm_pack_dt,  " Main Bill Head Excl
          lt_excl_subhead     TYPE STANDARD TABLE OF zipd_adm_bill_sh,  " Sub Bill Head Excl
          lt_excl_material    TYPE STANDARD TABLE OF zipd_adm_pck_srv,  " Material Excl
          lt_bed_items        TYPE STANDARD TABLE OF zipd_bed_item,
          lt_packages         TYPE STANDARD TABLE OF zipd_adm_pack_hd,
          lt_billhead         TYPE STANDARD TABLE OF ty_billhead,
          lt_subbillhead      TYPE STANDARD TABLE OF ty_subbillhead,
          lt_packitem         TYPE STANDARD TABLE OF ty_packitem,
          ls_billhead         LIKE LINE OF lt_billhead,
          ls_subbillhead      LIKE LINE OF lt_subbillhead,
          ls_packitem         LIKE LINE OF lt_packitem,
          lt_bed_daily_charge TYPE tt_bed_charge,
          ls_bed_daily_charge LIKE LINE OF lt_bed_daily_charge,
          lt_daily_charges    TYPE tt_daily_charges,
          lt_aggregated       TYPE tt_daily_charges,
          lt_so_items         TYPE zcl_debit_memo_api_handler=>tt_deep_item_create,
          ls_header_so        TYPE yipd_posting_bill_scom=>tys_a_debit_memo_request_type,
          lo_api_handler      TYPE REF TO zcl_debit_memo_api_handler,
          lv_curr_date        TYPE zdate,
          lv_discharge_date   TYPE zdate,
          lv_discharge_time   TYPE ztime,
          discount            TYPE zdiscount,
          lv_is_self_payer    TYPE abap_boolean,
          lt_added_packages   TYPE TABLE OF string,
          ls_ipd_salesorder   TYPE ty_salesorder.

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""14.04.2026
    DATA: lt_partner TYPE STANDARD TABLE OF yipd_posting_bill_scom=>tys_a_debit_memo_req_partner_t WITH DEFAULT KEY,
          ls_partner TYPE yipd_posting_bill_scom=>tys_a_debit_memo_req_partner_t.
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*   Fetch System Time and Date
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(sysdatetime).
    CONVERT TIME STAMP sysdatetime TIME ZONE time_zone INTO TIME DATA(sys_time).
    CONVERT TIME STAMP sysdatetime TIME ZONE time_zone INTO DATE DATA(sys_date).
    IF sy-subrc <> 0 OR lv_discharge_date IS INITIAL.
      lv_discharge_date = sys_date. " Fallback if not discharged yet
      lv_discharge_time = sys_time.
    ENDIF.

    "  Fetch Patient Details------------------------------------------
    SELECT SINGLE zloc_detl FROM zpatient_reg WHERE customerid = @iv_patient_id
      INTO @DATA(lv_location).
    lv_location = to_upper( lv_location ).
    SELECT SINGLE * FROM zbp_masterdata WHERE upper( location ) = upper( @lv_location ) AND role = 'CRM000' AND distchannel = 'IP' AND division = 'IP'
      INTO @DATA(ls_bp_sales).
    SELECT SINGLE * FROM zbp_masterdata WHERE upper( location ) = upper( @lv_location ) AND role = 'FLCU00'
    INTO @DATA(ls_bp_company).
    IF lv_location = 'KOLKATA'.
      DATA(lv_plant)    = 'KL01'.
    ELSE.
      lv_plant          = 'SL01'.
    ENDIF.

    " Fetch Admission details-----------------------------------
    SELECT SINGLE * FROM zipd_adm
      WHERE patient_id = @iv_patient_id
        AND adm_id     = @iv_adm_id
        INTO @DATA(ls_admission).

    IF sy-subrc <> 0.
      lx_error = 'Admission record not found.'.

      RETURN.
    ENDIF.

    " Check Payer Type for Half-Day Logic------------------------------------
    IF ls_admission-payer = 'ZIND' AND ls_admission-payeruhid = 'SELF'.
      lv_is_self_payer = abap_true.
    ELSE.
      lv_is_self_payer = abap_false.
    ENDIF.

    "  Fetch Discharge Details-----------------------------------------------
    SELECT SINGLE zeffectdt, ztime FROM zipd_discharge
      WHERE zadmissionid = @iv_adm_id
            INTO (@lv_discharge_date, @lv_discharge_time)      .
    "------------------------------------------------------------------------------------------------------------------------------------------------------
    " Fetch Packages and Exclusions
    "------------------------------------------------------------------------------------------------------------------------------------------------------
    SELECT * FROM zipd_adm_pack_hd
   WHERE patient_id = @iv_patient_id
     AND adm_id     = @iv_adm_id
     INTO TABLE @lt_packages.

    LOOP AT lt_packages INTO DATA(ls_packages).
      SELECT * FROM zipd_adm_pack_dt  WHERE admpack = @ls_packages-admpack AND  patient_id = @iv_patient_id
              AND adm_id     = @iv_adm_id  INTO TABLE @lt_excl_head.
      LOOP AT lt_excl_head INTO DATA(ls_excl_head).
        ls_billhead-billhead  = ls_excl_head-bill_head.
        ls_billhead-fromdate  = ls_packages-validfrom.
        ls_billhead-todate    = ls_packages-validto.
        APPEND ls_billhead TO lt_billhead.
        CLEAR ls_billhead.
      ENDLOOP.
      " Level 2: Sub Bill Head Exclusions
      SELECT * FROM zipd_adm_bill_sh  WHERE admpack = @ls_packages-admpack AND  patient_id = @iv_patient_id
        AND adm_id     = @iv_adm_id INTO TABLE @lt_excl_subhead.
      LOOP AT lt_excl_subhead INTO DATA(ls_excl_subhead).
        ls_subbillhead-subbillhead  = ls_excl_subhead-bill_subhead.
        ls_subbillhead-fromdate  = ls_packages-validfrom.
        ls_subbillhead-todate    = ls_packages-validto.
        APPEND ls_subbillhead TO lt_subbillhead.
        CLEAR ls_subbillhead.
      ENDLOOP.
      " Level 3: Specific Material Exclusions
      SELECT * FROM zipd_adm_pck_srv  WHERE admpack = @ls_packages-admpack AND  patient_id = @iv_patient_id
        AND adm_id     = @iv_adm_id INTO TABLE @lt_excl_material.
      LOOP AT lt_excl_material INTO DATA(ls_excl_material).
        ls_packitem-material  = ls_excl_material-matnr.
        ls_packitem-matdes = ls_excl_material-service.
        ls_packitem-date  = ls_excl_material-pkgdate.
        APPEND ls_packitem TO lt_packitem.
        CLEAR ls_packitem.
      ENDLOOP.
      SELECT SINGLE * FROM zbhead_hierar_hd WHERE matdes = @ls_packages-admpack INTO @DATA(ls_pack_dtl).
      APPEND VALUE #( material = ls_pack_dtl-matcode
                       rate     = ls_packages-pack_amount
                       qty      = 1 ) TO lt_daily_charges.
      CLEAR: ls_packages, ls_pack_dtl.
    ENDLOOP.

    "-------------------------------------------------------------------------------------------------------------------------------------------------------
    "  FETCH BED ITEMS
    "--------------------------------------------------------------------------------------------------------------------------------------------------------
    SELECT * FROM zipd_bed_item WHERE patient_id = @iv_patient_id AND adm_id = @iv_adm_id
            INTO TABLE @lt_bed_items.
    SORT lt_bed_items BY sl_no ASCENDING.
    " -----------------------------------------------------------------------
    " PROCESS BED CHARGES (12:00 PM to 12:00 PM Cycle Logic)
    " -----------------------------------------------------------------------
    lv_curr_date = ls_admission-adm_date.

    WHILE lv_curr_date <= lv_discharge_date.

      " --- 1. Find the Bed of the Day (Latest Transfer) ---
      DATA(lt_active_beds) = lt_bed_items.
      DELETE lt_active_beds WHERE fromdt > lv_curr_date OR todt < lv_curr_date.
      SORT lt_active_beds BY sl_no DESCENDING.

      READ TABLE lt_active_beds INTO DATA(ls_active_bed) INDEX 1.
      IF sy-subrc = 0.
        DATA(lv_rate_typ) = ls_active_bed-pre_rate_typ.
        DATA(lv_bed_rate) = ls_active_bed-charge.

        " --- 2. Fetch Material Number ---
        SELECT SINGLE material
          FROM zextc_bommaterialvh
          WHERE materialdescription = @lv_rate_typ
            AND plant               = @lv_plant
          INTO @DATA(ls_material).

        IF ls_material IS INITIAL.
          lx_error = |Material No. Not Found for { lv_rate_typ } { lv_plant } |.
          EXIT.
        ENDIF.

        " --- 3. Evaluate Cycles based on First, Middle, and Last Day ---

        " ---------------------------------------------------------------
        " SCENARIO A: Same Day Admission and Discharge
        " ---------------------------------------------------------------
        IF lv_curr_date = ls_admission-adm_date AND lv_curr_date = lv_discharge_date.

          " Morning Block (Arrived before 12 PM)
          IF ls_admission-adm_time < '120000'.
            DATA(lv_qty_am) = COND zquanty( WHEN lv_is_self_payer = abap_true THEN '0.50' ELSE '1.00' ).
            APPEND VALUE #( beddate = lv_curr_date material = ls_material matdes = lv_rate_typ rate = lv_bed_rate qty = lv_qty_am ) TO lt_bed_daily_charge.
          ENDIF.

          " Afternoon Block (Discharged after 12 PM)
          IF lv_discharge_time >= '120000'.
            DATA(lv_qty_pm) = COND zquanty( WHEN lv_is_self_payer = abap_true THEN '0.50' ELSE '1.00' ).
            APPEND VALUE #( beddate = lv_curr_date material = ls_material matdes = lv_rate_typ rate = lv_bed_rate qty = lv_qty_pm ) TO lt_bed_daily_charge.
          ENDIF.

          " ---------------------------------------------------------------
          " SCENARIO B: First Day of a Multi-Day Stay (Your exact requirement)
          " ---------------------------------------------------------------
        ELSEIF lv_curr_date = ls_admission-adm_date.

          " 1st Line: Morning Pre-Cycle (Admitted before 12 PM)
          IF ls_admission-adm_time < '120000'.
            DATA(lv_qty_pre) = COND zquanty( WHEN lv_is_self_payer = abap_true THEN '0.50' ELSE '1.00' ).
            APPEND VALUE #( beddate = lv_curr_date material = ls_material matdes = lv_rate_typ rate = lv_bed_rate qty = lv_qty_pre ) TO lt_bed_daily_charge.
          ENDIF.

          " 2nd Line: Standard Cycle (Starts at 12 PM today and goes to tomorrow)
          APPEND VALUE #( beddate = lv_curr_date material = ls_material matdes = lv_rate_typ rate = lv_bed_rate qty = '1.00' ) TO lt_bed_daily_charge.

          " ---------------------------------------------------------------
          " SCENARIO C: Last Day of a Multi-Day Stay
          " ---------------------------------------------------------------
        ELSEIF lv_curr_date = lv_discharge_date.

          " The Standard Cycle from yesterday covers the patient up until 12 PM today.
          " We ONLY append a line on the discharge date if they overstayed past 12 PM.
          IF lv_discharge_time >= '120000'.
            DATA(lv_qty_post) = 1 .
            APPEND VALUE #( beddate = lv_curr_date material = ls_material matdes = lv_rate_typ rate = lv_bed_rate qty = lv_qty_post ) TO lt_bed_daily_charge.
          ENDIF.

          " ---------------------------------------------------------------
          " SCENARIO D: Middle Days
          " ---------------------------------------------------------------
        ELSE.

          " Middle days just get the standard 12 PM to 12 PM full day charge
          APPEND VALUE #( beddate = lv_curr_date material = ls_material matdes = lv_rate_typ rate = lv_bed_rate qty = '1.00' ) TO lt_bed_daily_charge.

        ENDIF.

      ENDIF.

      " Move to the next calendar day
      lv_curr_date += 1.
      CLEAR: ls_material, lv_rate_typ, lv_bed_rate,ls_active_bed.
    ENDWHILE.


    SORT lt_bed_daily_charge BY beddate ASCENDING.
    LOOP AT lt_bed_daily_charge INTO ls_bed_daily_charge.
      SELECT SINGLE discount FROM zbillhead_disc
            WHERE billhead = 'BED CHARGES'
            AND payer = @ls_admission-payer
            AND payeruhid = @ls_admission-payerid INTO @discount.
      DATA(lv_bill_bed) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.
        LOOP AT lt_packages INTO DATA(ls_package).
          IF ls_package-validfrom <= ls_bed_daily_charge-beddate  AND ls_package-validto >= ls_bed_daily_charge-beddate.

            IF lt_billhead IS NOT INITIAL.
              LOOP AT lt_billhead INTO ls_billhead WHERE billhead = 'BED CHARGES'
              AND fromdate <= ls_bed_daily_charge-beddate  AND todate >= ls_bed_daily_charge-beddate.
                lv_bill_bed = abap_true.
              ENDLOOP.
            ELSE.
              lv_bill_bed = abap_false.
            ENDIF.

            " Check: Is the Sub Bill Head (Material Group) in the exclusion table?

            LOOP AT lt_packitem INTO ls_packitem WHERE material = ls_bed_daily_charge-material AND date = ls_bed_daily_charge-beddate .
              lv_bill_bed = abap_true.

            ENDLOOP.

          ENDIF.
        ENDLOOP." If the service is NOT covered by the package (or falls outside package dates), add it to daily charges
      ENDIF.

      IF lv_bill_bed = abap_true AND
      ls_bed_daily_charge-rate LE 5000.
        APPEND VALUE #( material = ls_bed_daily_charge-material
                        rate     = ls_bed_daily_charge-rate
                        disc     = discount
                        qty      = ls_bed_daily_charge-qty
                        mattype = 'ZBED' ) TO lt_daily_charges.
      ELSEIF  lv_bill_bed = abap_true AND
           (  ls_bed_daily_charge-matdes NE 'ICU'
           AND ls_bed_daily_charge-matdes NE 'PICU'
           AND ls_bed_daily_charge-matdes NE 'NICU'
           AND ls_bed_daily_charge-matdes NE 'ITU'
           AND ls_bed_daily_charge-matdes NE 'ICU LEVEL 1'
           AND ls_bed_daily_charge-matdes NE 'BURN UNIT'
           AND ls_bed_daily_charge-matdes NE 'ISOLATED WARD' ) AND ls_bed_daily_charge-rate GT 5000.
        APPEND VALUE #( material = ls_bed_daily_charge-material
                           rate     = ls_bed_daily_charge-rate
                           disc     = discount
                           qty      = ls_bed_daily_charge-qty
                           cgst     = '2.5'
                           sgst     = '2.5'
                           mattype  = 'ZBED' ) TO lt_daily_charges.
      ELSEIF  lv_bill_bed = abap_true AND
           (  ls_bed_daily_charge-matdes EQ 'ICU'
           OR ls_bed_daily_charge-matdes EQ 'PICU'
           OR ls_bed_daily_charge-matdes EQ 'NICU'
           OR ls_bed_daily_charge-matdes EQ 'ITU'
           OR ls_bed_daily_charge-matdes EQ 'ICU LEVEL 1'
           OR ls_bed_daily_charge-matdes EQ 'BURN UNIT'
           OR ls_bed_daily_charge-matdes EQ 'ISOLATED WARD' ) AND ls_bed_daily_charge-rate GT 5000.
        APPEND VALUE #( material = ls_bed_daily_charge-material
                     rate     = ls_bed_daily_charge-rate
                     disc     = discount
                     qty      = ls_bed_daily_charge-qty
                     mattype = 'ZBED' ) TO lt_daily_charges.

      ENDIF.
      CLEAR: ls_pharmacy_items, ls_packitem, ls_billhead, ls_subbillhead, lv_bill_bed, discount.
    ENDLOOP.
    " -------------------------------------------------------------------------------------------------------------------------------------------------------
    "  FETCH SERVICE DATA
    " -------------------------------------------------------------------------------------------------------------------------------------------------------
    " Fetch only non-cancelled service items for the patient/admission
    SELECT * FROM zipd_spr_item WHERE patientid = @iv_patient_id AND adm_id = @iv_adm_id
        AND cancle IS INITIAL INTO TABLE @lt_service_items.
    SORT lt_service_items BY zdate ASCENDING.

    LOOP AT lt_service_items INTO DATA(ls_service).
      SELECT SINGLE discount FROM zbillhead_disc
      WHERE billhead = 'INVESTIGATIONS'
      AND payer = @ls_admission-payer
      AND payeruhid = @ls_admission-payerid INTO @discount.

      SELECT SINGLE discount FROM zbillhead_disc
      WHERE mtart = 'ZEQUIP'
      AND payer = @ls_admission-payer
      AND payeruhid = @ls_admission-payerid INTO @DATA(equip_discount).
      DATA(lv_bill_service) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.
        LOOP AT lt_packages INTO ls_package.
          IF ls_package-validfrom <= ls_bed_daily_charge-beddate  AND ls_package-validto >= ls_bed_daily_charge-beddate.

            IF lt_billhead IS NOT INITIAL.
              LOOP AT lt_billhead INTO ls_billhead WHERE billhead = 'INVESTIGATIONS'
              AND fromdate <= ls_service-zdate  AND todate >= ls_service-zdate.
                lv_bill_service = abap_true.
              ENDLOOP.
            ELSE.
              lv_bill_service = abap_false.
            ENDIF.
            IF lt_subbillhead IS NOT INITIAL.
              SELECT SINGLE * FROM zfinalbillhead WHERE mtart = @ls_service-matgrp INTO @DATA(ls_subbillhead_txt).
              LOOP AT lt_subbillhead INTO ls_subbillhead WHERE subbillhead = ls_subbillhead_txt-subbillhead
              AND fromdate <= ls_service-zdate
              AND todate >= ls_service-zdate.
                lv_bill_service = abap_true.
              ENDLOOP.
            ELSE.
              lv_bill_service = abap_false.
            ENDIF.
          ENDIF.
        ENDLOOP.

      ENDIF.
      " Check: Is the Sub Bill Head (Material Group) in the exclusion table?

      LOOP AT lt_packitem INTO ls_packitem WHERE material = ls_service-matnr AND date = ls_service-zdate .
        lv_bill_service = abap_true.
      ENDLOOP.


      IF lv_bill_service = abap_true AND ls_service-matgrp NE 'ZEQUIP' AND ls_service-matgrp NE 'ZEQU_PROC'.
        APPEND VALUE #( material = ls_service-matnr
                        rate     = ls_service-charge
                        disc     = discount
                        qty      = ls_service-zqty
                        mattype = ls_service-matgrp ) TO lt_daily_charges.
      ELSEIF lv_bill_service = abap_true AND ls_service-matgrp EQ 'ZEQUIP' OR ls_service-matgrp EQ 'ZEQU_PROC'.
        APPEND VALUE #( material = ls_service-matnr
                        rate     = ls_service-charge
                        disc     = equip_discount
                        qty      = ls_service-zqty
                        mattype = ls_service-matgrp ) TO lt_daily_charges.
      ENDIF.
      CLEAR: ls_service, ls_packitem, ls_billhead, ls_subbillhead, lv_bill_service, discount, equip_discount.
    ENDLOOP.
    " ------------------------------------------------------------------------------------------------------------------------------------------------------
    "  FETCH PHARMACY DATA
    " ------------------------------------------------------------------------------------------------------------------------------------------------------
    SELECT * FROM zphr_drug_itm WHERE zpatient_id = @iv_patient_id AND adm_id = @iv_adm_id
        AND cancel IS INITIAL INTO TABLE @lt_pharmacy_mat.
    SELECT * FROM zpharmacy_bill WHERE zpatient_id = @iv_patient_id AND adm_id = @iv_adm_id
     INTO TABLE @lt_pharmacy_hd.
    SORT lt_pharmacy_hd BY zdate ASCENDING.
    LOOP AT lt_pharmacy_hd INTO DATA(wa_phar_hdr).
      LOOP AT lt_pharmacy_mat INTO DATA(wa_phar_item) WHERE zphar_bill_no = wa_phar_hdr-zphar_bill_no.
        ls_pharmacy_items-zpatient_id   = wa_phar_item-zpatient_id.
        ls_pharmacy_items-adm_id        = wa_phar_item-adm_id     .
        ls_pharmacy_items-billdate      = wa_phar_hdr-zeff_date   .
        ls_pharmacy_items-itm_no        = wa_phar_item-itm_no     .
        ls_pharmacy_items-drug_batch    = wa_phar_item-drug_batch .
        ls_pharmacy_items-drug_des      = wa_phar_item-drug_des   .
        ls_pharmacy_items-matkl         = wa_phar_item-matkl      .
        ls_pharmacy_items-batch         = wa_phar_item-batch      .
        ls_pharmacy_items-exp_dt        = wa_phar_item-exp_dt     .
        ls_pharmacy_items-zrate         = wa_phar_item-zrate      .
        ls_pharmacy_items-zqty          = wa_phar_item-zqty       .
        ls_pharmacy_items-zdisc_per     = wa_phar_item-zdisc_per  .
        ls_pharmacy_items-znet_amt      = wa_phar_item-znet_amt   .
        APPEND ls_pharmacy_items TO lt_pharmacy_items.
        CLEAR: ls_pharmacy_items, wa_phar_item.
      ENDLOOP.
      CLEAR : wa_phar_hdr.
    ENDLOOP.
    SORT lt_pharmacy_items BY billdate ASCENDING.
    LOOP AT lt_pharmacy_items INTO ls_pharmacy_items.
      SELECT SINGLE discount FROM zbillhead_disc
        WHERE mtart = 'ZPHAR'
        AND payer = @ls_admission-payer
        AND payeruhid = @ls_admission-payerid INTO @discount.
      DATA(lv_bill_phar) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.

        LOOP AT lt_packages INTO ls_package.

          IF ls_package-validfrom <= ls_bed_daily_charge-beddate  AND ls_package-validto >= ls_bed_daily_charge-beddate.

            IF lt_billhead IS NOT INITIAL.
              LOOP AT lt_billhead INTO ls_billhead WHERE billhead = 'PHARMACY'
              AND fromdate <= ls_pharmacy_items-billdate  AND todate >= ls_pharmacy_items-billdate.
                lv_bill_phar = abap_true.
              ENDLOOP.
            ELSE.
              lv_bill_phar = abap_false.
            ENDIF.

            " Check: Is the Sub Bill Head (Material Group) in the exclusion table?
            LOOP AT lt_packitem INTO ls_packitem WHERE material = ls_pharmacy_items-drug_batch AND date = ls_service-zdate .
              lv_bill_phar = abap_true.

            ENDLOOP.

          ENDIF.
        ENDLOOP.
      ENDIF.
      IF lv_bill_phar = abap_true.
        APPEND VALUE #( material = ls_pharmacy_items-drug_batch
                        rate     = ls_pharmacy_items-zrate
                        disc     = discount
                        qty      = ls_pharmacy_items-zqty
                        mattype = 'ZPHR' ) TO lt_daily_charges.
      ENDIF.
      CLEAR: ls_pharmacy_items, ls_packitem, ls_billhead, ls_subbillhead, lv_bill_phar, discount.
    ENDLOOP.
    " ------------------------------------------------------------------------------------------------------------------------------------------------------
    "  FETCH DOCTOR DATA
    " ------------------------------------------------------------------------------------------------------------------------------------------------------
    SELECT * FROM zipd_doc_item WHERE patient_id = @iv_patient_id AND adm_id = @iv_adm_id
         AND cancle IS INITIAL INTO TABLE @lt_docs.
    LOOP AT lt_docs INTO DATA(ls_docs).
      SELECT SINGLE discount FROM zbillhead_disc
        WHERE mtart = 'ZDOCTOR'
        AND payer = @ls_admission-payer
        AND payeruhid = @ls_admission-payerid INTO @discount.
      DATA(lv_bill_doc) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.

        LOOP AT lt_packages INTO ls_package.

          IF ls_package-validfrom <= ls_bed_daily_charge-beddate  AND ls_package-validto >= ls_bed_daily_charge-beddate.

            IF lt_billhead IS NOT INITIAL.
              LOOP AT lt_billhead INTO ls_billhead WHERE billhead = 'DOCTOR FEES'
              AND fromdate <= ls_docs-sdate  AND todate >= ls_docs-sdate.
                lv_bill_doc = abap_true.
              ENDLOOP.
            ELSE.
              lv_bill_doc = abap_false.
            ENDIF.

            " Check: Is the Sub Bill Head (Material Group) in the exclusion table?
            LOOP AT lt_packitem INTO ls_packitem WHERE material = ls_docs-doc_visit_id AND date = ls_docs-sdate .
              lv_bill_doc = abap_true.

            ENDLOOP.

          ENDIF.
        ENDLOOP.
      ENDIF.
      IF lv_bill_doc = abap_true.
        SELECT SINGLE materialno  FROM ztb039 WHERE  type = @ls_docs-doctype INTO @lv_doc_matnr.
        IF lv_doc_matnr IS INITIAL.

          lx_error = |Material Not Found for { ls_docs-doctype } |.
          EXIT.
        ENDIF.
        APPEND VALUE #( material = lv_doc_matnr
                        rate     = ls_docs-charge
                        disc     = discount
                        qty      = 1
                        mattype  = 'ZDOC' ) TO lt_daily_charges.
      ENDIF.
      CLEAR: ls_pharmacy_items, ls_packitem, ls_billhead, ls_subbillhead, lv_bill_doc, lv_doc_matnr, discount.
    ENDLOOP.

    " ------------------------------------------------------------------------------------------------------------------------------------------------------
    "  FETCH SURGERY DATA
    " ------------------------------------------------------------------------------------------------------------------------------------------------------
    SELECT * FROM zipd_surg_drug_i WHERE patientid = @iv_patient_id AND admid = @iv_adm_id
        AND cancel IS INITIAL INTO TABLE @lt_surg_drug.

    SELECT * FROM zipd_surg_mate_i WHERE patientid = @iv_patient_id AND admid = @iv_adm_id
    AND cancel IS INITIAL INTO TABLE @lt_surg_mat.

    SELECT * FROM zipd_surg_role_i WHERE patientid = @iv_patient_id AND admid = @iv_adm_id
    AND cancel IS INITIAL INTO TABLE @lt_surg_role.

    LOOP AT lt_surg_mat INTO DATA(ls_mat) WHERE matnr IS NOT INITIAL .
      IF ls_mat-matgrp EQ 'ZTHEATRE'.
        lv_ot_theatre = lv_ot_theatre + ls_mat-rate.
        lv_theatre = lv_theatre +  ls_mat-rate.
      ENDIF.
      IF ls_admission-payer = 'ZPPN'.                                                  "Change for disc only payer PPN on 11.02.26
        IF lv_ot_theatre IS NOT INITIAL.
          SELECT SINGLE * FROM zfinalbillhead WHERE billhead = 'OPERATION CHARGES' AND subbillhead = 'THEATER CHARGES' INTO @DATA(dis_bill_head).
          IF sy-subrc EQ 0.
            SELECT SINGLE discount FROM zbillhead_disc WHERE billhead = 'OPERATION CHARGES' AND payer = @ls_admission-payer AND payeruhid = @ls_admission-payerid INTO @discount.
          ENDIF.
        ELSE.
          SELECT SINGLE discount FROM zbillhead_disc WHERE billhead = 'OPERATION CHARGES' AND payer = @ls_admission-payer AND payeruhid = @ls_admission-payerid INTO @discount.
        ENDIF.
      ENDIF.
      DATA(lv_bill_surgery) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.
        LOOP AT lt_packages INTO ls_package.
          IF ls_package-validfrom <= ls_mat-sydate  AND ls_package-validto >= ls_mat-sydate.


            IF lt_subbillhead IS NOT INITIAL AND ls_mat-matgrp EQ 'ZTHEATRE'.

              LOOP AT lt_subbillhead INTO ls_subbillhead WHERE subbillhead = 'THEATER CHARGES'
              AND fromdate <= ls_mat-sydate
              AND todate >= ls_mat-sydate.
                lv_bill_surgery = abap_true.
              ENDLOOP.

            ELSE.
              lv_bill_surgery = abap_false.
            ENDIF.
            IF lt_subbillhead IS NOT INITIAL.
              LOOP AT lt_subbillhead INTO ls_subbillhead WHERE ( subbillhead = 'THEATER CHARGES' OR subbillhead = 'CONS/ DIS/ MEDICINES'  )
                            AND fromdate <= ls_mat-sydate
                            AND todate >= ls_mat-sydate.
                LOOP AT lt_packitem INTO ls_packitem WHERE matdes = ls_mat-material AND date = ls_mat-sydate .
                  lv_bill_surgery = abap_true.
                ENDLOOP.
              ENDLOOP.
            ELSE.
              lv_bill_surgery = abap_false.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.

      IF lv_bill_surgery = abap_true.
        SELECT SINGLE material  FROM zsurg_material WHERE  productgroup = @ls_mat-matgrp INTO @DATA(lv_surg_mat_matnr).
        APPEND VALUE #( material = lv_surg_mat_matnr
                        rate     = ls_mat-rate
                        disc     = discount
                        qty      = 1
                        mattype  = 'ZOT' ) TO lt_daily_charges.
      ENDIF.
      CLEAR: ls_mat, ls_packitem, ls_billhead, ls_subbillhead, lv_bill_surgery, lv_surg_mat_matnr, discount.

    ENDLOOP.
    LOOP AT lt_surg_drug INTO DATA(ls_drug).
      IF ls_admission-payer = 'ZPPN'.                                                  "Change for disc only payer PPN on 11.02.26
        IF lv_theatre IS NOT INITIAL.
          SELECT SINGLE * FROM zfinalbillhead WHERE billhead = 'OPERATION CHARGES' AND subbillhead = 'THEATER CHARGES' INTO @dis_bill_head.
          IF sy-subrc EQ 0.
            SELECT SINGLE discount FROM zbillhead_disc WHERE billhead = 'OPERATION CHARGES' AND payer = @ls_admission-payer AND payeruhid = @ls_admission-payerid INTO @discount.
          ENDIF.
        ELSE.
          SELECT SINGLE discount FROM zbillhead_disc WHERE billhead = 'OPERATION CHARGES' AND payer = @ls_admission-payer AND payeruhid = @ls_admission-payerid INTO @discount.
        ENDIF.
      ENDIF.

      DATA(lv_surg_drug) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.
        LOOP AT lt_packages INTO ls_package.
          IF ls_package-validfrom <= ls_drug-sydate  AND ls_package-validto >= ls_drug-sydate.
            IF lt_subbillhead IS NOT INITIAL.

              LOOP AT lt_subbillhead INTO ls_subbillhead WHERE subbillhead = 'CONS/ DIS/ MEDICINES'
              AND fromdate <= ls_drug-sydate
              AND todate >= ls_drug-sydate.
                lv_surg_drug = abap_true.
              ENDLOOP.
            ELSE.
              lv_surg_drug = abap_false.
            ENDIF.

          ENDIF.
        ENDLOOP.
      ENDIF.
      IF lv_surg_drug = abap_true.
        APPEND VALUE #( material = ls_drug-material
                        rate     = ls_drug-rate
                        disc     = discount
                        qty      = 1
                        mattype  = 'ZOT' ) TO lt_daily_charges.
      ENDIF.
      CLEAR: ls_drug, ls_packitem, ls_billhead, ls_subbillhead, lv_surg_drug, discount.
    ENDLOOP.

    LOOP AT lt_surg_role INTO DATA(ls_role).
      SELECT FROM zvh_role_play FIELDS value_position, value_low, text INTO TABLE @DATA(it_vh).
      SORT: it_vh BY value_position.
*it_vh[ 1 ]-text
      DATA(surgent) = to_upper( it_vh[ 1 ]-text ) .
      DATA(anth) = to_upper( it_vh[ 2 ]-text ) .
      DATA(assi) = to_upper( it_vh[ 3 ]-text ) .
      DATA(oth) = to_upper( it_vh[ 4 ]-text ) .
      DATA(pead) = to_upper( it_vh[ 5 ]-text ).
      DATA(card) = to_upper( it_vh[ 6 ]-text ).
      DATA(tran) = to_upper( it_vh[ 7 ]-text ).
      IF ls_admission-payer = 'ZPPN'.                                                  "Change for disc only payer PPN on 11.02.26
        IF lv_theatre IS NOT INITIAL.
          SELECT SINGLE * FROM zfinalbillhead WHERE billhead = 'OPERATION CHARGES' AND subbillhead = 'THEATER CHARGES' INTO @dis_bill_head.
          IF sy-subrc EQ 0.
            SELECT SINGLE discount FROM zbillhead_disc WHERE billhead = 'OPERATION CHARGES' AND payer = @ls_admission-payer AND payeruhid = @ls_admission-payerid INTO @discount.
          ENDIF.
        ELSE.
          SELECT SINGLE discount FROM zbillhead_disc WHERE billhead = 'OPERATION CHARGES' AND payer = @ls_admission-payer AND payeruhid = @ls_admission-payerid INTO @discount.
        ENDIF.
      ENDIF.
      DATA(lv_surg_role) = abap_true. " Default to billing the service
      IF lt_packages IS NOT INITIAL.
        LOOP AT lt_packages INTO ls_package.
          IF ls_package-validfrom <= ls_role-sydate  AND ls_package-validto >= ls_role-sydate.
            IF lt_subbillhead IS NOT INITIAL.
              LOOP AT lt_subbillhead INTO ls_subbillhead WHERE ( subbillhead = 'THEATER CHARGES' OR subbillhead = 'CONS/ DIS/ MEDICINES'  )
                            AND fromdate <= ls_mat-sydate
                            AND todate >= ls_mat-sydate.
                LOOP AT lt_packitem INTO ls_packitem WHERE matdes = ls_mat-material AND date = ls_mat-sydate .
                  lv_surg_role = abap_true.
                ENDLOOP.
              ENDLOOP.
            ELSE.
              lv_surg_role = abap_false.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.
      DATA lv_role_matgrp TYPE zsurg_material-productgroup.
      IF ls_role-rolepl = surgent.
        lv_role_matgrp = 'ZSURGEON'.
      ELSEIF ls_role-rolepl = anth.
        lv_role_matgrp = 'ZANATHES'.
      ELSEIF ls_role-rolepl = assi.
        lv_role_matgrp = 'ZASSIST'.
      ELSEIF ls_role-rolepl = oth.
        lv_role_matgrp = 'ZOTHSPECI'.
      ELSEIF ls_role-rolepl = pead.
        lv_role_matgrp = 'ZOTHSPECI'.
      ELSEIF ls_role-rolepl = card.
        lv_role_matgrp = 'ZOTHSPECI'.
      ELSEIF ls_role-rolepl = tran.
        lv_role_matgrp = 'ZOTHSPECI'.
      ENDIF.
      IF lv_surg_role = abap_true.
        SELECT SINGLE material  FROM zsurg_material WHERE  productgroup = @lv_role_matgrp INTO @DATA(lv_surg_role_matnr).
        APPEND VALUE #( material = lv_surg_role_matnr
                        rate     = ls_role-fees
                        disc     = discount
                        qty      = 1
                        mattype  = 'ZOT' ) TO lt_daily_charges.
      ENDIF.
      CLEAR: ls_mat, ls_packitem, ls_billhead, ls_subbillhead, lv_surg_role, lv_surg_mat_matnr, discount, lv_role_matgrp.
    ENDLOOP.


    """"''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
    "main loop
    LOOP AT lt_daily_charges INTO DATA(ls_charge).
      READ TABLE lt_aggregated ASSIGNING FIELD-SYMBOL(<fs_agg>)
        WITH KEY material = ls_charge-material rate = ls_charge-rate.
      IF sy-subrc = 0.
        <fs_agg>-qty = <fs_agg>-qty + ls_charge-qty.
      ELSE.
        APPEND ls_charge TO lt_aggregated.
      ENDIF.
    ENDLOOP.


    " 7. Prepare Sales Order Header
    ls_header_so-debit_memo_request_type = 'DR'.
    ls_header_so-sddocument_reason = '001'.
    ls_header_so-sales_organization = ls_bp_sales-salesorg.
    ls_header_so-distribution_channel = 'IP'.
    ls_header_so-organization_division = 'IP'.
    ls_header_so-sold_to_party = iv_patient_id.
    ls_header_so-debit_memo_request_date = CONV datn( sys_date ).
    ls_header_so-purchase_order_by_customer = iv_adm_id.
    ls_header_so-customer_purchase_order_da = CONV datn( sys_date ).
    ls_header_so-pricing_date = CONV datn( sys_date ).
    ls_header_so-transaction_currency = 'INR'.
    ls_header_so-customer_tax_classificatio = '0'.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""14.04.2026
*    Prepare Parter Data

    " Bill To (RE)
    ls_partner-partner_function = 'RE'.
    ls_partner-customer         = ls_admission-payerid.
    APPEND ls_partner TO lt_partner.

    CLEAR ls_partner.

    " Payer (RG)
    ls_partner-partner_function = 'RG'.
    ls_partner-customer         = ls_admission-payerid.
    APPEND ls_partner TO lt_partner.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    " 8. Prepare Sales Order Items
    DATA(lv_item_no) = 0.
    LOOP AT lt_aggregated INTO DATA(ls_agg).

      SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @ls_agg-material AND plant = @lv_plant INTO @DATA(ls_matnr).
      IF ls_matnr-profitcenter IS INITIAL.
*        SHIFT ls_agg-material LEFT DELETING LEADING '0'.
        lx_error = |Profit Center Not Found for { ls_agg-material } |.
        EXIT.
      ENDIF.
      lv_item_no += 10.

      APPEND INITIAL LINE TO lt_so_items ASSIGNING FIELD-SYMBOL(<ls_so_item>).
      <ls_so_item>-item-debit_memo_request_item = lv_item_no.
      <ls_so_item>-item-material                = ls_matnr-material.
      <ls_so_item>-item-pricing_date            = CONV datn( sys_date ).

      " Convert Decimal Qty to String/Char
      <ls_so_item>-item-requested_quantity      = |{ ls_agg-qty }|.
      <ls_so_item>-item-requested_quantity_unit = 'EA'.
      <ls_so_item>-profit_center                = ls_matnr-profitcenter.
      <ls_so_item>-plant                        = lv_plant.

      " Add Pricing Condition
      APPEND VALUE #(
      debit_memo_request_item = lv_item_no
      pricing_procedure_step = pricing_procedure_step_10
      condition_type         = condition_type_zpr0
      condition_rate_value   = ls_agg-rate
      condition_currency     = currency
      condition_quantity_unit     = cond_quant_unit
      transaction_currency        = currency
                    ) TO <ls_so_item>-to_pricing_element.
      IF ls_agg-disc IS NOT INITIAL.
        APPEND VALUE #(
               debit_memo_request_item = lv_item_no
               pricing_procedure_step = pricing_procedure_step_30
               condition_type         = condition_type_zk07
               condition_rate_value   = ls_agg-disc
               condition_currency     = currency
               condition_quantity_unit     = cond_quant_unit
               transaction_currency        = currency
               ) TO <ls_so_item>-to_pricing_element.
      ENDIF.

      CLEAR : ls_matnr.
    ENDLOOP.


    " Call Sales Order API
    CREATE OBJECT lo_api_handler.
    DATA(ls_response) = lo_api_handler->create_debitmemo(
      EXPORTING
        ls_header = ls_header_so
        lt_partner = lt_partner "14.04.2026
        lt_item   = lt_so_items
      IMPORTING
        lx_error  = ev_error
    ).
    IF ev_error IS NOT INITIAL.
      lx_error = ev_error.
    ENDIF.
    " Call Invoice API
    DATA(obj_invoice) = NEW zcl_inv_api_handler(  ).

    DATA(lv_salesorder) = CONV vbeln( |{ ls_response-debit_memo_request  ALPHA = IN }| ) .
    ipd_salesorder =   ls_response-debit_memo_request .
    IF lv_salesorder IS NOT INITIAL.
      TRY.
          obj_invoice->createinvoice( lv_sales_order = lv_salesorder ).
        CATCH cx_static_check.
          "handle exception
      ENDTRY.
    ENDIF.

    " 10. Update Bill Header Table with generated Sales Order
*    IF ls_ipd_salesorder-ev_error IS INITIAL AND ls_response-header-debit_memo_request IS NOT INITIAL.
*      ls_ipd_salesorder-ev_salesorder = ls_response-header-debit_memo_request.
*
**      UPDATE zipd_fbill_hdr
**         SET salesorder = @ls_ipd_salesorder-ev_salesorder
**       WHERE patient_id = @iv_patient_id
**         AND adm_id     = @iv_adm_id.
**      COMMIT WORK AND WAIT.
*    ENDIF.


  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(obj) = NEW zcl_standard_api_ipd(  ).

    DATA : lv_admission TYPE zadm_id VALUE 'IPA4000813', "'IPA4000729',
           lv_patient   TYPE zadm_id VALUE '1000300597'. "'1000300542'.

    DATA(lv_sale) = obj->process_ipd_sales_order(
                          iv_patient_id       = lv_patient
                          iv_adm_id         = lv_admission  ).


    UPDATE zipd_fbill_hdr
       SET salesorder = @lv_sale
     WHERE patient_id = @lv_patient
       AND adm_id     = @lv_admission.
    COMMIT WORK AND WAIT.

    DATA(lt_final) = lv_sale.


  ENDMETHOD.
ENDCLASS.

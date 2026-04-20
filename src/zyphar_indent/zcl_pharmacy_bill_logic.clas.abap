CLASS zcl_pharmacy_bill_logic DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    " Use CDS Types instead of DB Tables
    TYPES: tt_indent_hdr  TYPE TABLE FOR READ RESULT zhims_i_phar_indent_hdr,
           tt_indent_item TYPE TABLE FOR READ RESULT zhims_i_phar_indent_hdr\_child.

    CLASS-METHODS create_bill_via_eml
      IMPORTING
        it_indent_hdr  TYPE tt_indent_hdr
        it_indent_item TYPE tt_indent_item
        iv_identifier  TYPE string DEFAULT 'CRT'.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PHARMACY_BILL_LOGIC IMPLEMENTATION.


  METHOD create_bill_via_eml.
    DATA: ls_bill      TYPE zpharmacy_bill,
          lt_drug_item TYPE STANDARD TABLE OF zphr_drug_itm,
          ls_drug_item TYPE zphr_drug_itm.

    DATA: lv_bill_no TYPE zadm_id.
    DATA: c_code TYPE c LENGTH 2 VALUE 'PH'.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZPHR_BILL'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    LOOP AT it_indent_hdr INTO DATA(ls_indent).

      " 1. Check existing bill
      SELECT SINGLE * FROM zpharmacy_bill
        WHERE indentno = @ls_indent-indno INTO @DATA(ls_existing_bill).
      IF ls_existing_bill-med_mov_doc IS INITIAL.
        IF ls_existing_bill IS NOT INITIAL.
          lv_bill_no = ls_existing_bill-zphar_bill_no.
        ENDIF.

        " --- CREATE LOGIC ---
        IF iv_identifier = 'CRT' AND ls_existing_bill IS INITIAL.

          " Generate New Bill No
          TRY.

              DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).

              lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
                                                                                     iv_interval          = lv_interval
                                                                                     iv_quantity          = lv_quantity
                                                                           IMPORTING ev_number            = lv_number
                                                                                     ev_returned_quantity = lv_returned_quantity
                                                                                    ).
              SHIFT  lv_number LEFT DELETING LEADING '0'.
              lv_bill_no = |{ c_code }|  && |{ lv_number }|.
            CATCH cx_number_ranges INTO DATA(lr_error).
              CONTINUE.
          ENDTRY.


          " --- UPDATE LOGIC ---
        ELSEIF iv_identifier = 'UPD' AND ls_existing_bill IS INITIAL.
          CONTINUE. " Cannot update missing bill
        ENDIF.

        IF lv_bill_no IS INITIAL. CONTINUE. ENDIF.

        " 2. Fetch Auxiliary Data
        SELECT SINGLE payeruhid, bill_phar FROM zipd_adm WHERE adm_id = @ls_indent-admid
          INTO (@DATA(lv_payeruhid), @DATA(lv_bill_st)).

        SELECT SINGLE admpack, noday_stay, pack_amount, dbillfrom, dbillto
          FROM zipd_adm_pack_hd
          WHERE adm_id = @ls_indent-admid
            AND dbillfrom LE @ls_indent-inddat
            AND dbillto   GE @ls_indent-inddat
          INTO @DATA(ls_package).

        DATA(lv_pack_details) = ''.
        IF sy-subrc = 0.
          DATA(lv_d1) = |{ ls_package-dbillfrom DATE = USER }|.
          DATA(lv_d2) = |{ ls_package-dbillto DATE = USER }|.
          lv_pack_details = |{ ls_package-admpack } Amt: { ls_package-pack_amount } Days: { ls_package-noday_stay }, From { lv_d1 } to { lv_d2 }|.
        ENDIF.

        SELECT SINGLE floor, ward_no FROM zbed_master_dtld WHERE bedid = @ls_indent-bedno
          INTO @DATA(ls_bed_dtld).

        DATA(lv_location) = 'KLIP'.
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @ls_indent-paitentid INTO @DATA(lv_pat_loc).
        IF lv_pat_loc = 'SILIGURI'. lv_location = 'SLIP'. ENDIF.

        " 3. Map Header Data (Direct DB Structure)
        CLEAR ls_bill.
        ls_bill-zphar_bill_no   = lv_bill_no.
        ls_bill-zpatient_id     = ls_indent-paitentid.
        ls_bill-zipd_patient_id = ls_indent-admid.
        ls_bill-adm_id          = ls_indent-admid.
        ls_bill-indentno        = ls_indent-indno.
        ls_bill-bedid           = ls_indent-bedno.
        ls_bill-packagedets     = lv_pack_details.
        ls_bill-payername       = lv_payeruhid.
        ls_bill-medrequired     = ls_indent-medrequired.
        ls_bill-zhosp_dr        = ls_indent-doctor.
        ls_bill-zcust_status    = 'IPD PATIEN'.
        ls_bill-indentcond      = 'PENDING'.
        ls_bill-customer_status = |Indent From { ls_indent-dept }|.
        ls_bill-indentfloor     = |Floor:{ ls_bed_dtld-floor } Ward:{ ls_bed_dtld-ward_no }|.
        ls_bill-indentstatus    = ls_indent-status.
        ls_bill-pat_name        = ls_indent-patname.
        ls_bill-zbill_setlmnt   = lv_bill_st.
        ls_bill-indentauthcheck = 'Cross-checked between the E-Medicine card and Doctor advice'.
        ls_bill-zeff_time       = ls_indent-indtime.
        ls_bill-zdate           = ls_indent-inddat.
        ls_bill-zbased_on       = 'HMIS'.
        ls_bill-stlocation      = lv_location.

        " Timestamp Logic
        GET TIME STAMP FIELD DATA(lv_ts).
        IF iv_identifier = 'CRT'.
          ls_bill-zcreatedby = sy-uname.
          ls_bill-zcreatedat = lv_ts.
        ELSE.
          " Preserve creation info on update
          ls_bill-zcreatedby = ls_existing_bill-zcreatedby.
          ls_bill-zcreatedat = ls_existing_bill-zcreatedat.
          ls_bill-zchngdby   = sy-uname.
          ls_bill-zlastchanged = lv_ts.
        ENDIF.

        " ** DIRECT DB UPDATE (HEADER) **
        MODIFY zpharmacy_bill FROM @ls_bill.

        " 4. Process Items
        " For UPD, clear old items to rebuild
        IF iv_identifier = 'UPD'.
          DELETE FROM zphr_drug_itm WHERE zphar_bill_no = @lv_bill_no.
        ENDIF.

        CLEAR: lt_drug_item.
        " Get next available Item Number
        SELECT MAX( itm_no ) FROM zphr_drug_itm WHERE zphar_bill_no = @lv_bill_no INTO @DATA(lv_max_item).
        DATA(lv_itm_ctr) = lv_max_item.

        LOOP AT it_indent_item INTO DATA(ls_itm) WHERE indno = ls_indent-indno.

          " Check Kit
          SELECT * FROM zmole_i
            WHERE sfmolecule = @ls_itm-sfmolecule
              AND matnr      = @ls_itm-matnr
              AND location   = @ls_itm-location
            INTO TABLE @DATA(lt_kit).

          IF sy-subrc = 0 AND lt_kit IS NOT INITIAL.
            " Kit Logic
            LOOP AT lt_kit INTO DATA(ls_kit_comp).
              lv_itm_ctr += 1.
              CLEAR ls_drug_item.
              ls_drug_item-zphar_bill_no = lv_bill_no.
              ls_drug_item-zpatient_id   = ls_indent-paitentid.
              ls_drug_item-adm_id        = ls_indent-admid.
              ls_drug_item-stlocation    = lv_location.
              ls_drug_item-itm_no        = lv_itm_ctr.
              ls_drug_item-matkl         = ls_kit_comp-moleculename.
              ls_drug_item-zqty          = ls_kit_comp-qty * ls_itm-qty1.
              ls_drug_item-indent_qty    = ls_kit_comp-qty * ls_itm-qty1.
*            ls_drug_item-drug_des      = ls_kit_comp-moleculename.

              " Mandatory Audit Fields
              ls_drug_item-zcreatedby    = sy-uname.
              ls_drug_item-zcreatedat    = lv_ts.

              APPEND ls_drug_item TO lt_drug_item.
            ENDLOOP.
          ELSE.
            " Standard Item Logic
            lv_itm_ctr += 1.
            CLEAR ls_drug_item.
            ls_drug_item-zphar_bill_no = lv_bill_no.
            ls_drug_item-zpatient_id   = ls_indent-paitentid.
            ls_drug_item-adm_id        = ls_indent-admid.
            ls_drug_item-stlocation    = lv_location.
            ls_drug_item-itm_no        = lv_itm_ctr.
            ls_drug_item-matkl         = ls_itm-molecule.
            ls_drug_item-zqty          = ls_itm-qty1.
            ls_drug_item-indent_qty    = ls_itm-qty1.
*          ls_drug_item-drug_des      = ls_itm-molecule.
            ls_drug_item-zcreatedby    = sy-uname.
            ls_drug_item-zcreatedat    = lv_ts.

            APPEND ls_drug_item TO lt_drug_item.
          ENDIF.
        ENDLOOP.

        " ** DIRECT DB UPDATE (ITEMS) **
        IF lt_drug_item IS NOT INITIAL.
          MODIFY zphr_drug_itm FROM TABLE @lt_drug_item.
        ENDIF.
        CLEAR : ls_indent, ls_existing_bill, lv_bill_no, lv_max_item, ls_itm, lt_kit, ls_kit_comp.
      ENDIF.
    ENDLOOP.


  ENDMETHOD.
ENDCLASS.

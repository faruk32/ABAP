CLASS lhc_zhims_i_phar_indent_itm DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS check_item FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_indent_itm~check_item.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_phar_indent_itm RESULT result.
    METHODS setquanfield FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_indent_itm~setquanfield.
    METHODS setpharmacybill FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_indent_itm~setpharmacybill.

ENDCLASS.

CLASS lhc_zhims_i_phar_indent_itm IMPLEMENTATION.

  METHOD check_item.
    DATA reported_patient LIKE LINE OF reported-zhims_i_phar_indent_itm.
    DATA failed_patient LIKE LINE OF failed-zhims_i_phar_indent_itm.
    DATA lt_ind_molecule TYPE STANDARD TABLE OF zphar_indent_itm.

    READ ENTITY  IN LOCAL MODE "ZHIMS_I_PHAR_BILL
    zhims_i_phar_indent_itm  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(pharbillitem)
    FAILED DATA(pharbillitem_read_failed).

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE "ZHIMS_I_PHAR_BILL
    ENTITY zhims_i_phar_indent_hdr  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(pharbillhdr)
    FAILED DATA(pharbillhdr_read_failed).

    MOVE-CORRESPONDING pharbillitem TO lt_ind_molecule.
    IF pharbillitem IS INITIAL.
      reported_patient-%msg = new_message_with_text(
                                                              severity = if_abap_behv_message=>severity-error
                                                              text       = |No molecules selected. Select at least one molecule.| ).
      APPEND reported_patient TO reported-zhims_i_phar_indent_itm.
      failed_patient-%key = pharbillitem[ 1 ]-%key.
      APPEND failed_patient TO failed-zhims_i_phar_indent_itm.
      CLEAR : reported_patient, failed_patient.
    ELSE.
      LOOP AT pharbillitem INTO DATA(ls_item).
        IF ls_item-qty1 LE 0.
          reported_patient-%msg = new_message_with_text(
                                                                  severity = if_abap_behv_message=>severity-error
                                                                  text       = |Quantity cannot be zero. Select at least one item.| ).
          APPEND reported_patient TO reported-zhims_i_phar_indent_itm.
          failed_patient-%key = pharbillitem[ 1 ]-%key.
          APPEND failed_patient TO failed-zhims_i_phar_indent_itm.
          CLEAR : reported_patient, failed_patient.
        ENDIF.
      ENDLOOP.
    ENDIF.

    LOOP AT pharbillitem INTO DATA(ls_ind_item).
      SELECT SINGLE * FROM zphar_ipd_serv
      WHERE upper( molecule ) = upper( @ls_ind_item-Molecule )
      INTO @DATA(ipd_serv).

      IF ipd_serv IS NOT INITIAL AND ls_ind_item-Servpackage IS INITIAL.
        reported_patient-%msg = new_message_with_text(
                                                                   severity = if_abap_behv_message=>severity-error
                                                                   text       = |Maintain Service Package in this { ls_ind_item-Molecule }| ).
        APPEND reported_patient TO reported-zhims_i_phar_indent_itm.
        failed_patient-%key = pharbillitem[ 1 ]-%key.
        APPEND failed_patient TO failed-zhims_i_phar_indent_itm.
        CLEAR : reported_patient, failed_patient.
      ENDIF.
      IF ipd_serv IS NOT INITIAL.
        LOOP AT lt_ind_molecule INTO DATA(wa_ser) WHERE molecule = ls_ind_item-Molecule.
          SELECT SINGLE  * FROM zphar_indent_itm
          WHERE indno =  @ls_ind_item-Indno
          AND molecule = @ls_ind_item-Molecule
          INTO @DATA(lv_moleccule).

          DATA lv_count TYPE i.
          lv_count += 1.
          IF lv_count = 2.
            reported_patient-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-error
                                                         text       = | Duplicate { wa_ser-molecule } Entry | ).

            APPEND reported_patient  TO reported-zhims_i_phar_indent_itm.
            APPEND failed_patient TO failed-zhims_i_phar_indent_itm.
            CLEAR : reported_patient, failed_patient.

          ELSEIF lv_moleccule IS NOT INITIAL.
            reported_patient-%msg = new_message_with_text(
                                                        severity = if_abap_behv_message=>severity-error
                                                        text       = | Duplicate { wa_ser-molecule } Entry | ).

            APPEND reported_patient  TO reported-zhims_i_phar_indent_itm.
            APPEND failed_patient TO failed-zhims_i_phar_indent_itm.
            CLEAR : reported_patient, failed_patient.
          ENDIF.
        ENDLOOP.
        CLEAR : lv_count, lt_ind_molecule, ipd_serv.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
        ENTITY zhims_i_phar_indent_itm  ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(pharbillhdr)
        FAILED DATA(pharbillhdr_read_failed).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PHARIDNT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).
      SELECT SINGLE * FROM zpharmacy_bill WHERE indentno = @ls_pharbillhdr-indno
      AND zpatient_id = @ls_pharbillhdr-paitentid
      AND zipd_patient_id = @ls_pharbillhdr-admid INTO @DATA(ls_bill).

      SELECT SINGLE * FROM zphar_indent_itm WHERE paitentid = @ls_pharbillhdr-paitentid
      AND  indno = @ls_pharbillhdr-indno
      AND  admid = @ls_pharbillhdr-admid
      AND itemno = @ls_pharbillhdr-itemno
      INTO @DATA(indent_item_db).

      SELECT SINGLE * FROM zphar_ipd_serv
      WHERE upper( molecule ) = upper( @ls_pharbillhdr-Molecule )
      INTO @DATA(ls_phar_serv).

      APPEND VALUE #(
    %tky = ls_pharbillhdr-%tky

    %update = COND #( WHEN ( ls_bill-med_mov_doc IS INITIAL AND ls_auth-updateflag = abap_true )
                            OR indent_item_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
    %delete =  COND #( WHEN ( ls_bill-med_mov_doc IS INITIAL AND ls_auth-deleteflag = abap_true )
                            OR indent_item_db IS INITIAL
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
    %field-Servpackage =     COND #( WHEN ls_pharbillhdr-Molecule IS NOT INITIAL AND ls_phar_serv IS NOT INITIAL
                                    THEN if_abap_behv=>fc-f-mandatory
                                    ELSE if_abap_behv=>fc-f-read_only )

    ) TO result.

      CLEAR: ls_phar_serv.
    ENDLOOP.
  ENDMETHOD.

  METHOD setquanfield.
    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
         ENTITY zhims_i_phar_indent_itm  ALL FIELDS
         WITH CORRESPONDING #( keys )
         RESULT DATA(pharbillhdr)
         FAILED DATA(pharbillhdr_read_failed).
    DATA(quan) = 'EA'.
    LOOP AT pharbillhdr INTO DATA(ls_item).
      IF  ls_item-quanfield IS INITIAL.
        MODIFY ENTITY IN LOCAL MODE zhims_i_phar_indent_itm
                 UPDATE FIELDS ( quanfield )
                 WITH VALUE #( ( %key = ls_item-%key
                                 %is_draft = ls_item-%is_draft
                                 quanfield = quan
                             %control = VALUE #(
                            quanfield    = if_abap_behv=>mk-on

                           ) ) ) .
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD setpharmacybill.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zhims_i_phar_indent_hdr DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_phar_indent_hdr IMPLEMENTATION.

  METHOD save_modified.
    DATA: ls_bill TYPE zpharmacy_bill.
    DATA: lt_drug_item TYPE TABLE OF zphr_drug_itm,
          ls_drug_item TYPE zphr_drug_itm.

*    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).
    DATA : lt_phar_ind_crt TYPE STANDARD TABLE OF zphar_indent,
           ls_phar_ind_crt TYPE  zphar_indent,
           lt_phar_ind_upd TYPE STANDARD TABLE OF zphar_indent.
    DATA : lt_phar_item_crt TYPE STANDARD TABLE OF zphar_indent_itm,
           ls_phar_item_crt TYPE zphar_indent_itm,
           lt_phar_item_upd TYPE STANDARD TABLE OF zphar_indent_itm.
    CONSTANTS: c_min  TYPE i VALUE 10000000,
               c_max  TYPE i VALUE 19999999,
               c_code TYPE char03 VALUE 'PH'.
    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.
    DATA lv_bill_no TYPE zpharmacy_bill-zphar_bill_no.
    DATA lv_identifier TYPE char03.

    IF create-zhims_i_phar_indent_hdr IS NOT INITIAL.
      LOOP AT create-zhims_i_phar_indent_hdr INTO DATA(ls_hdr_crt).
        ls_phar_ind_crt-paitentid       = ls_hdr_crt-paitentid      .

        ls_phar_ind_crt-indno           = ls_hdr_crt-indno          .
        ls_phar_ind_crt-admid           = ls_hdr_crt-admid          .
        ls_phar_ind_crt-patname         = ls_hdr_crt-patname        .
        ls_phar_ind_crt-inddat          = ls_hdr_crt-inddat         .
        ls_phar_ind_crt-indtime         = ls_hdr_crt-indtime        .
        ls_phar_ind_crt-bedno           = ls_hdr_crt-bedno.
        ls_phar_ind_crt-medrequired     = ls_hdr_crt-medrequired .
        ls_phar_ind_crt-paycat          = ls_hdr_crt-paycat         .
        ls_phar_ind_crt-doctor          = ls_hdr_crt-doctor         .
        ls_phar_ind_crt-nurse           = ls_hdr_crt-nurse          .
        ls_phar_ind_crt-remarks         = ls_hdr_crt-remarks        .
        ls_phar_ind_crt-authcheck       = ls_hdr_crt-authcheck .
        ls_phar_ind_crt-dept            = ls_hdr_crt-dept           .
        ls_phar_ind_crt-status          = ls_hdr_crt-status         .
        ls_phar_ind_crt-dat             = ls_hdr_crt-dat            .
        ls_phar_ind_crt-zcreatedat      = ls_hdr_crt-zcreatedat.
        ls_phar_ind_crt-zlcllastchanged = ls_hdr_crt-zlcllastchanged.
        ls_phar_ind_crt-zlastchanged    = ls_hdr_crt-zlastchanged   .
        lv_identifier = 'CRT'.
        APPEND ls_phar_ind_crt TO lt_phar_ind_crt.
        CLEAR ls_phar_ind_crt.

      ENDLOOP.
    ENDIF.
    IF update-zhims_i_phar_indent_hdr IS NOT INITIAL.
      lt_phar_ind_crt = CORRESPONDING #( update-zhims_i_phar_indent_hdr ).
      lv_identifier = 'UPD'.
    ENDIF.
    IF create-zhims_i_phar_indent_itm IS NOT INITIAL.
      LOOP AT create-zhims_i_phar_indent_itm INTO DATA(ls_item_crt).
        ls_phar_item_crt-paitentid        = ls_item_crt-paitentid       .
        ls_phar_item_crt-indno            = ls_item_crt-indno           .
        ls_phar_item_crt-admid            = ls_item_crt-admid           .
        ls_phar_item_crt-itemno           = ls_item_crt-itemno          .
        ls_phar_item_crt-molecule         = ls_item_crt-molecule        .
        ls_phar_item_crt-qty1             = ls_item_crt-qty1            .
        ls_phar_item_crt-matnr            = ls_item_crt-matnr           .
        ls_phar_item_crt-location         = ls_item_crt-location        .
        ls_phar_item_crt-sfmolecule       = ls_item_crt-sfmolecule      .
        ls_phar_item_crt-zlastchanged     = ls_item_crt-zlastchanged    .
        ls_phar_item_crt-zlcllastchanged  = ls_item_crt-zlcllastchanged .
        APPEND ls_phar_item_crt TO lt_phar_item_crt.
        CLEAR ls_phar_item_crt.
      ENDLOOP.
    ENDIF.
    IF update-zhims_i_phar_indent_itm IS NOT INITIAL.
      lt_phar_item_crt = CORRESPONDING #( update-zhims_i_phar_indent_itm ).
    ENDIF.

    " This method triggers after the primary Indent entity is saved.
    " We use it to trigger the creation of the Pharmacy Bill.

    DATA: lt_indents_crt TYPE TABLE FOR READ IMPORT zhims_i_phar_indent_hdr,
          lt_indents_upd TYPE TABLE FOR READ IMPORT zhims_i_phar_indent_hdr.

    " 1. Handle Created Indents
    IF create-zhims_i_phar_indent_hdr IS NOT INITIAL.
      lt_indents_crt = CORRESPONDING #( create-zhims_i_phar_indent_hdr ).

      " Read full data for the new indents
      READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
        ENTITY zhims_i_phar_indent_hdr
          ALL FIELDS WITH CORRESPONDING #( lt_indents_crt )
          RESULT DATA(lt_indent_data_crt)
        ENTITY zhims_i_phar_indent_hdr BY \_child
          ALL FIELDS WITH CORRESPONDING #( lt_indents_crt )
          RESULT DATA(lt_indent_items_crt).

      " Call Logic Class
      zcl_pharmacy_bill_logic=>create_bill_via_eml(
        it_indent_hdr  = lt_indent_data_crt
        it_indent_item = lt_indent_items_crt
        iv_identifier  = 'CRT'
      ).
    ENDIF.

    " 2. Handle Updated Indents (Optional, if needed)
    IF update-zhims_i_phar_indent_hdr IS NOT INITIAL.
      lt_indents_upd = CORRESPONDING #( update-zhims_i_phar_indent_hdr ).

      READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
        ENTITY zhims_i_phar_indent_hdr
          ALL FIELDS WITH CORRESPONDING #( lt_indents_upd )
          RESULT DATA(lt_indent_data_upd)
        ENTITY zhims_i_phar_indent_hdr BY \_child
          ALL FIELDS WITH CORRESPONDING #( lt_indents_upd )
          RESULT DATA(lt_indent_items_upd).

      zcl_pharmacy_bill_logic=>create_bill_via_eml(
        it_indent_hdr  = lt_indent_data_upd
        it_indent_item = lt_indent_items_upd
        iv_identifier  = 'UPD'
      ).
    ENDIF.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "* Start of: LOG Generation for Pharmacy Indent | Pritam Chattopadhyay
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

*---------------------------------------------------------------------*
*data declarations
*---------------------------------------------------------------------*
    DATA: lt_phar_ind_hdr    TYPE STANDARD TABLE OF zphar_indent,
          lt_phar_ind_hd_log TYPE STANDARD TABLE OF zph_indnt_hd_log,
          ls_phar_ind_hd_log TYPE zph_indnt_hd_log,
          lt_phar_ind_itm    TYPE STANDARD TABLE OF zphar_indent_itm,
          lt_phar_ind_it_log TYPE STANDARD TABLE OF zph_indnt_it_log,
          ls_phar_ind_it_log TYPE zph_indnt_it_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_nr_object             TYPE c LENGTH 12 VALUE 'ZNR_PHINDT',
          lv_interval_log          TYPE c LENGTH 2 VALUE '1',
          lv_quantity_log          TYPE n LENGTH 20 VALUE '1',
          lv_year_log              TYPE n LENGTH 4 VALUE 2025,
          lv_number_log            TYPE n LENGTH 20,
          lv_returned_quantity_log TYPE n LENGTH 20.

* Number range instance
    DATA lo_get_number_log TYPE REF TO cl_numberrange_buffer.
    lo_get_number_log = cl_numberrange_buffer=>get_instance( ).

*---------------------------------------------------------------------*
* CREATE Operation
*---------------------------------------------------------------------*
    IF create-zhims_i_phar_indent_hdr IS NOT INITIAL.
      lt_phar_ind_hdr = CORRESPONDING #( create-zhims_i_phar_indent_hdr MAPPING
          paitentid       = paitentid
          indno           = indno
          admid           = admid
          bedno           = bedno
          patname         = patname
          inddat          = inddat
          indtime         = indtime
          paycat          = paycat
          payeruhid       = payeruhid
          doctor          = doctor
          nurse           = nurse
          remarks         = remarks
          dept            = dept
          status          = status
          dat             = dat
          medrequired     = medrequired
          attachment      = attachment
          mimetype        = mimetype
          filename        = filename
          authcheck       = authcheck
          zcreatedby      = zcreatedby
          zcreatedat      = zcreatedat
          zchngdby        = zchngdby
          zlastchanged    = zlastchanged
          zlcllastchanged = zlcllastchanged ).

      TRY.
          lo_get_number_log->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_nr_object }|
                      iv_interval = lv_interval_log
                      iv_quantity = lv_quantity_log
            IMPORTING ev_number = lv_number_log
                      ev_returned_quantity = lv_returned_quantity_log ).
          SHIFT lv_number_log LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_create).
      ENDTRY.

      LOOP AT lt_phar_ind_hdr INTO DATA(ls_phar_ind_hdr_create).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_phar_ind_hd_log.
        MOVE-CORRESPONDING ls_phar_ind_hdr_create TO ls_phar_ind_hd_log.
        ls_phar_ind_hd_log-logid              = lv_number_log.
        ls_phar_ind_hd_log-zchangedby         = sy-uname.
        ls_phar_ind_hd_log-zchangeat          = ztime.
        ls_phar_ind_hd_log-changing_operation = 'CREATE'.
        APPEND ls_phar_ind_hd_log TO lt_phar_ind_hd_log.
      ENDLOOP.

      IF lt_phar_ind_hd_log IS NOT INITIAL.
        INSERT zph_indnt_hd_log FROM TABLE @lt_phar_ind_hd_log.
      ENDIF.

* CREATE Items
      IF create-zhims_i_phar_indent_itm IS NOT INITIAL.
        lt_phar_ind_itm = CORRESPONDING #( create-zhims_i_phar_indent_itm MAPPING
            paitentid       = paitentid
            indno           = indno
            admid           = admid
            itemno          = itemno
            molecule        = molecule
            quan_field      = quanfield
            qty1            = qty1

            zlastchanged    = zlastchanged
            zlcllastchanged = zlcllastchanged ).

        LOOP AT lt_phar_ind_itm INTO DATA(ls_phar_ind_itm_create).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_phar_ind_it_log.
          MOVE-CORRESPONDING ls_phar_ind_itm_create TO ls_phar_ind_it_log.
          ls_phar_ind_it_log-logid              = lv_number_log.
          ls_phar_ind_it_log-zchangedby         = sy-uname.
          ls_phar_ind_it_log-zchangeat          = ztime.
          ls_phar_ind_it_log-changing_operation = 'CREATE'.
          APPEND ls_phar_ind_it_log TO lt_phar_ind_it_log.
        ENDLOOP.

        IF lt_phar_ind_it_log IS NOT INITIAL.
          INSERT zph_indnt_it_log FROM TABLE @lt_phar_ind_it_log.
        ENDIF.
      ENDIF.
    ENDIF.

*---------------------------------------------------------------------*
* UPDATE Operation
*---------------------------------------------------------------------*
    IF update-zhims_i_phar_indent_hdr IS NOT INITIAL.
      lt_phar_ind_hdr = CORRESPONDING #( update-zhims_i_phar_indent_hdr MAPPING
          paitentid       = paitentid
          indno           = indno
          admid           = admid
          bedno           = bedno
          patname         = patname
          inddat          = inddat
          indtime         = indtime
          paycat          = paycat
          payeruhid       = payeruhid
          doctor          = doctor
          nurse           = nurse
          remarks         = remarks
          dept            = dept
          status          = status
          dat             = dat
          medrequired     = medrequired
          attachment      = attachment
          mimetype        = mimetype
          filename        = filename
          authcheck       = authcheck
          zcreatedby      = zcreatedby
          zcreatedat      = zcreatedat
          zchngdby         = zchngdby
          zlastchanged    = zlastchanged
          zlcllastchanged = zlcllastchanged ).

      TRY.
          lo_get_number_log->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_nr_object }|
                      iv_interval = lv_interval_log
                      iv_quantity = lv_quantity_log
            IMPORTING ev_number = lv_number_log
                      ev_returned_quantity = lv_returned_quantity_log ).
          SHIFT lv_number_log LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_update).
      ENDTRY.

      LOOP AT lt_phar_ind_hdr INTO DATA(ls_phar_ind_hdr_update).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_phar_ind_hd_log.
        MOVE-CORRESPONDING ls_phar_ind_hdr_update TO ls_phar_ind_hd_log.
        ls_phar_ind_hd_log-logid              = lv_number_log.
        ls_phar_ind_hd_log-zchangedby         = sy-uname.
        ls_phar_ind_hd_log-zchangeat          = ztime.
        ls_phar_ind_hd_log-changing_operation = 'UPDATE'.
        APPEND ls_phar_ind_hd_log TO lt_phar_ind_hd_log.
      ENDLOOP.

      IF lt_phar_ind_hd_log IS NOT INITIAL.
        INSERT zph_indnt_hd_log FROM TABLE @lt_phar_ind_hd_log.
      ENDIF.

* UPDATE Items
      IF update-zhims_i_phar_indent_itm IS NOT INITIAL.
        lt_phar_ind_itm = CORRESPONDING #( update-zhims_i_phar_indent_itm MAPPING
            paitentid       = paitentid
            indno           = indno
            admid           = admid
            itemno          = itemno
            molecule        = molecule
            quan_field      = quanfield
            qty1            = qty1


            zlastchanged    = zlastchanged
            zlcllastchanged = zlcllastchanged ).

        LOOP AT lt_phar_ind_itm INTO DATA(ls_phar_ind_itm_update).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_phar_ind_it_log.
          MOVE-CORRESPONDING ls_phar_ind_itm_update TO ls_phar_ind_it_log.
          ls_phar_ind_it_log-logid              = lv_number_log.
          ls_phar_ind_it_log-zchangedby         = sy-uname.
          ls_phar_ind_it_log-zchangeat          = ztime.
          ls_phar_ind_it_log-changing_operation = 'UPDATE'.
          APPEND ls_phar_ind_it_log TO lt_phar_ind_it_log.
        ENDLOOP.

        IF lt_phar_ind_it_log IS NOT INITIAL.
          INSERT zph_indnt_it_log FROM TABLE @lt_phar_ind_it_log.
        ENDIF.
      ENDIF.
    ENDIF.

*---------------------------------------------------------------------*
* DELETE Operation
*---------------------------------------------------------------------*
    IF delete-zhims_i_phar_indent_hdr IS NOT INITIAL.
      lt_phar_ind_hdr = CORRESPONDING #( delete-zhims_i_phar_indent_hdr
*          MAPPING
*          PAITENTID       = PAITENTID
*          INDNO           = INDNO
*          ADMID           = ADMID
*          BEDNO           = BEDNO
*          PATNAME         = PATNAME
*          INDDAT          = INDDAT
*          INDTIME         = INDTIME
*          PAYCAT          = PAYCAT
*          PAYERUHID       = PAYERUHID
*          DOCTOR          = DOCTOR
*          NURSE           = NURSE
*          REMARKS         = REMARKS
*          DEPT            = DEPT
*          STATUS          = STATUS
*          DAT             = DAT
*          MEDREQUIRED     = MEDREQUIRED
*          ATTACHMENT      = ATTACHMENT
*          MIMETYPE        = MIMETYPE
*          FILENAME        = FILENAME
*          AUTHCHECK       = AUTHCHECK
*          ZCREATEDBY      = ZCREATEDBY
*          ZCREATEDAT      = ZCREATEDAT
*          ZCHNGBY         = ZCHNGBY
*          ZLASTCHANGED    = ZLASTCHANGED
*          ZLCLLASTCHANGED = ZLCLLASTCHANGED
          ).

      TRY.
          lo_get_number_log->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_nr_object }|
                      iv_interval = lv_interval_log
                      iv_quantity = lv_quantity_log
            IMPORTING ev_number = lv_number_log
                      ev_returned_quantity = lv_returned_quantity_log ).
          SHIFT lv_number_log LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_delete).
      ENDTRY.

      LOOP AT lt_phar_ind_hdr INTO DATA(ls_phar_ind_hdr_delete).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_phar_ind_hd_log.
        MOVE-CORRESPONDING ls_phar_ind_hdr_delete TO ls_phar_ind_hd_log.
        ls_phar_ind_hd_log-logid              = lv_number_log.
        ls_phar_ind_hd_log-zchangedby         = sy-uname.
        ls_phar_ind_hd_log-zchangeat          = ztime.
        ls_phar_ind_hd_log-changing_operation = 'DELETE'.
        APPEND ls_phar_ind_hd_log TO lt_phar_ind_hd_log.
      ENDLOOP.

      IF lt_phar_ind_hd_log IS NOT INITIAL.
        INSERT zph_indnt_hd_log FROM TABLE @lt_phar_ind_hd_log.
      ENDIF.

* DELETE Items
      IF delete-zhims_i_phar_indent_itm IS NOT INITIAL.
        lt_phar_ind_itm = CORRESPONDING #( delete-zhims_i_phar_indent_itm
*            MAPPING
*            PAITENTID       = PAITENTID
*            INDNO           = INDNO
*            ADMID           = ADMID
*            ITEMNO          = ITEMNO
*            MOLECULE        = MOLECULE
*            QUAN_FIELD      = QUAN_FIELD
*            QTY1            = QTY1
*            MOLECULES       = MOLECULES
*            QTY2            = QTY2
*            ZLASTCHANGED    = ZLASTCHANGED
*            ZLCLLASTCHANGED = ZLCLLASTCHANGED
            ).

        LOOP AT lt_phar_ind_itm INTO DATA(ls_phar_ind_itm_delete).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_phar_ind_it_log.
          MOVE-CORRESPONDING ls_phar_ind_itm_delete TO ls_phar_ind_it_log.
          ls_phar_ind_it_log-logid              = lv_number_log.
          ls_phar_ind_it_log-zchangedby         = sy-uname.
          ls_phar_ind_it_log-zchangeat          = ztime.
          ls_phar_ind_it_log-changing_operation = 'DELETE'.
          APPEND ls_phar_ind_it_log TO lt_phar_ind_it_log.
        ENDLOOP.

        IF lt_phar_ind_it_log IS NOT INITIAL.
          INSERT zph_indnt_it_log FROM TABLE @lt_phar_ind_it_log.
        ENDIF.
      ENDIF.
    ENDIF.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "* End of: LOG Generation for Pharmacy Indent
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_phar_indent_hdr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 1000000,
               c_max  TYPE i VALUE 1999999,
               c_code TYPE char03 VALUE 'IND'.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_phar_indent_hdr RESULT result.
    METHODS setpredefined FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_indent_hdr~setpredefined.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_indent_hdr~mandatory_field_check.
    METHODS print_indent FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_indent_hdr~print_indent.
    METHODS setbed FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_indent_hdr~setbed.
    METHODS checkitem FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_indent_hdr~checkitem.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_phar_indent_hdr RESULT result.
    METHODS settime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_indent_hdr~settime.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_phar_indent_hdr RESULT result.


    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_phar_indent_hdr.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_phar_indent_hdr\_child.

************************FOR PRINT**********************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

**********************************************************************

ENDCLASS.

CLASS lhc_zhims_i_phar_indent_hdr IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.



  METHOD earlynumbering_create.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZNR_PHR_IN'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2026.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    SELECT MAX( indno ) FROM zphar_indent INTO @DATA(max_ph_in).
    SELECT SINGLE MAX( indno ) FROM zphar_indent_dt INTO @DATA(max_ph_in_dt).
    DATA(id_max) = CONV i( max_ph_in+3(7) ).
    DATA(id_max1) = CONV i( max_ph_in_dt+3(7) ).
    IF id_max IS INITIAL OR id_max LT c_min.
      id_max = c_min.
      IF id_max1 IS NOT INITIAL AND id_max1 GE id_max.
        id_max = id_max1.
*          id_max += 1.
      ELSE.
        id_max = c_min.
      ENDIF.
    ELSE.
      IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
        id_max = id_max1.
*          id_max += 1.
      ELSE.
        id_max += 1.
      ENDIF.
    ENDIF.
    LOOP AT entities INTO DATA(entity).
      SELECT MAX( admissionid ) FROM zipd_adm_vh WHERE uhid = @entity-paitentid  INTO @DATA(lv_ipdid).
      IF entity-%is_draft = if_abap_behv=>mk-on.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.


        entity-indno = |{ c_code }|  && |{ id_max }| .
        entity-admid = lv_ipdid.
        APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_phar_indent_hdr.

      ELSE.
        DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).

        TRY.
            lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
                                                                                   iv_interval          = lv_interval
                                                                                   iv_quantity          = lv_quantity
*                                                                                       iv_ignore_buffer     = abap_true
*                                                                           iv_toyear   = lv_year
                                                                         IMPORTING ev_number            = lv_number
                                                                                   ev_returned_quantity = lv_returned_quantity
                                                                                  ).
          CATCH cx_number_ranges.
            "handle exception
        ENDTRY.
        SHIFT  lv_number LEFT DELETING LEADING '0'.
        entity-indno = |{ c_code }|  && |{ lv_number }| .
        entity-admid = lv_ipdid.
        APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_phar_indent_hdr.

      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_child.

    SELECT paitentid AS pat_id, itemno AS slno, admid AS adm_id , indno AS indno FROM zphar_indent_idt
      FOR ALL ENTRIES IN @entities
      WHERE indno = @entities-indno
       INTO TABLE @DATA(lt_tab_draft).

    IF lt_tab_draft IS INITIAL.
      SELECT paitentid AS pat_id, admid AS adm_id,itemno  AS slno,  indno AS indno FROM zphar_indent_itm
    FOR ALL ENTRIES IN @entities
    WHERE indno = @entities-indno

     INTO TABLE @DATA(lt_tab_db).
    ENDIF.



    DATA(lt_final_keys) = entities.


    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      IF lt_tab_db IS NOT INITIAL.
        SELECT MAX( slno ) FROM @lt_tab_db AS itemkeysid
           WHERE indno  = @ls_final_key-indno
           INTO @DATA(lv_itemno_db) .

      ELSEIF lt_tab_draft IS NOT INITIAL.
        SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
        WHERE  indno = @ls_final_key-indno
        INTO @DATA(lv_itemno_draft) .
      ENDIF.

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF lt_tab_db IS NOT INITIAL.
          lv_itemno_db += 1.
          ls_item-itemno = lv_itemno_db.

        ELSEIF lt_tab_draft IS NOT INITIAL.
          lv_itemno_draft += 1.
          ls_item-itemno = lv_itemno_draft.
        ENDIF.
        ls_item-paitentid = ls_final_key-paitentid.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_phar_indent_itm.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD setpredefined.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_indent_hdr, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_indent_hdr,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_indent_hdr,
          lv_effdate    TYPE zhims_i_phar_indent_hdr-inddat,
          lv_efftime    TYPE zhims_i_phar_indent_hdr-indtime.
    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE "ZHIMS_I_PHAR_BILL
 ENTITY zhims_i_phar_indent_hdr  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(pharbillhdr)
 FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      IF ls_pharbillhdr-inddat IS NOT INITIAL.
        lv_effdate = ls_pharbillhdr-inddat.
      ELSE.
        lv_effdate = systime_date.
      ENDIF.
      IF ls_pharbillhdr-indtime IS NOT INITIAL.
        lv_efftime = ls_pharbillhdr-indtime.
      ELSE.
        lv_efftime = systime_local.
      ENDIF.
      SELECT SINGLE concatenated_name FROM zhims_i_patient_reg WHERE customerid = @ls_pharbillhdr-paitentid INTO @DATA(lv_pat_name).
      SELECT SINGLE payeruhid FROM zipd_adm WHERE adm_id = @ls_pharbillhdr-admid INTO @DATA(lv_payeruhid).
*      SELECT SINGLE name FROM zi_payer_rate_hd WHERE uhid = @lv_payeruhid INTO @DATA(lv_payername).

      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-admid
                                              AND fromdt LE @lv_effdate
                                              AND todt   GE @lv_effdate
      INTO  @DATA(max_slno).

      IF max_slno IS INITIAL.
        DATA lv_slno TYPE zipd_bed_item-sl_no.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-admid
        INTO  @DATA(max_slno1).
        lv_slno = max_slno1.
      ELSE.
        lv_slno = max_slno.
      ENDIF.
      SELECT SINGLE presentbedid , changablebedid FROM zipd_bed_item WHERE adm_id = @ls_pharbillhdr-admid
                                                                     AND sl_no = @lv_slno
                                                                     AND sl_no NE 1
                                                                     INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_pharbillhdr-admid
      INTO @presentbed.
      ENDIF.
      SELECT SINGLE ward_desc FROM zbed_master_dtld WHERE bedid = @presentbed
      INTO @DATA(lv_department).

      MODIFY ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
      ENTITY zhims_i_phar_indent_hdr
       UPDATE
       FIELDS ( patname   inddat  indtime paycat  dept bedno ) WITH
         VALUE #(  (
                       %key      = ls_pharbillhdr-%key
                       %is_draft = ls_pharbillhdr-%is_draft
                       bedno     = presentbed
                       patname   = lv_pat_name
                       inddat    = lv_effdate
                       indtime   = lv_efftime
                       paycat    = lv_payeruhid
                       dept      = lv_department
                    %control = VALUE #(
                       patname     = if_abap_behv=>mk-on
                       inddat      = if_abap_behv=>mk-on
                       indtime     = if_abap_behv=>mk-on
                       paycat      = if_abap_behv=>mk-on
                       dept        = if_abap_behv=>mk-on
                       bedno       = if_abap_behv=>mk-on
                      ) ) )
         MAPPED mapped_resp
         FAILED failed_resp
         REPORTED  reported_resp.
    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_phar_indent_hdr.
    DATA reported_patient LIKE LINE OF reported-zhims_i_phar_indent_hdr.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
    ENTITY zhims_i_phar_indent_hdr
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_phar_indent_hdr
                FROM VALUE #( ( paitentid = entity-paitentid  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity paitentid = entity-paitentid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_phar_indent_hdr.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_phar_indent_hdr.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD __json2abap.

    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD print_indent.

    TYPES: BEGIN OF ty_phar_indent_item,
             indno    TYPE zphar_indent_itm-indno,
             itemno   TYPE zphar_indent_itm-itemno,
             molecule TYPE zphar_indent_itm-molecule,
             qty      TYPE zphar_indent_itm-qty1,
           END OF ty_phar_indent_item.

    TYPES: BEGIN OF ty_xml,
             patient_name TYPE zphar_indent-patname,
             indent_no    TYPE zphar_indent-indno,
             patient_id   TYPE zphar_indent-paitentid,
             bill_date    TYPE zphar_indent-inddat,
             bill_time    TYPE zphar_indent-indtime,
             bed_no       TYPE zphar_indent-bedno,
             authcheck    TYPE zphar_indent-authcheck,
             row1         TYPE STANDARD TABLE OF ty_phar_indent_item WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

*    TYPES: TT_SPR_ITEM TYPE STANDARD TABLE OF TY_SPR_ITEM WITH NON-UNIQUE DEFAULT KEY.
    DATA: wa_row1 TYPE ty_phar_indent_item,
          row1    TYPE STANDARD TABLE OF ty_phar_indent_item.
*          ROW1        TYPE STANDARD TABLE OF TY_SPR_ITEM.

    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
      ENTITY zhims_i_phar_indent_hdr  ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(lt_phar_indent_pdf)           "Pharmacy Indent
       FAILED DATA(lt_phar_indent_pdf_failed).

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
 ENTITY zhims_i_phar_indent_hdr BY \_child
 ALL FIELDS WITH CORRESPONDING #( lt_phar_indent_pdf )
 RESULT DATA(lt_phar_indent_item_pdf)
 FAILED DATA(lt_phar_indent_item_pdf_failed).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).


    LOOP AT lt_phar_indent_pdf ASSIGNING FIELD-SYMBOL(<fs_phar_indent_pdf>).
      CONVERT TIME STAMP <fs_phar_indent_pdf>-zcreatedat TIME ZONE time_zone INTO TIME DATA(systime_local).
      CONVERT TIME STAMP <fs_phar_indent_pdf>-zcreatedat TIME ZONE time_zone INTO DATE DATA(sys_date).
      wa_xml-indent_no       = <fs_phar_indent_pdf>-indno.
      wa_xml-patient_id      = <fs_phar_indent_pdf>-paitentid.
      wa_xml-patient_name    = <fs_phar_indent_pdf>-patname.
      wa_xml-bill_date       = sys_date.
      wa_xml-bill_time       = systime_local.
      wa_xml-bed_no          = <fs_phar_indent_pdf>-bedno.
      wa_xml-authcheck       = <fs_phar_indent_pdf>-authcheck.
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid =  @<fs_phar_indent_pdf>-paitentid  INTO @DATA(lv_location).
    ENDLOOP.

    LOOP AT lt_phar_indent_item_pdf ASSIGNING FIELD-SYMBOL(<fs_phar_indent_item_pdf>).

      wa_row1-indno     = <fs_phar_indent_item_pdf>-indno.
      wa_row1-itemno    = <fs_phar_indent_item_pdf>-itemno.
      wa_row1-molecule  = <fs_phar_indent_item_pdf>-molecule.
      wa_row1-qty       = <fs_phar_indent_item_pdf>-qty1.
*
      APPEND wa_row1 TO row1.
*      APPEND WA_SPR_ITEM TO ROW1.
      CLEAR: wa_row1.

    ENDLOOP.

    IF wa_xml IS NOT INITIAL.
      MOVE-CORRESPONDING row1 TO wa_xml-row1.
*    ELSE.
*      MOVE-CORRESPONDING IT_SPR_ITEM TO wa_xml-ipd_item.
    ENDIF.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ).

    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION zyphar_indent SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code) = http_response->get_status( ).
        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


        DATA(cookies) = http_response->get_cookies(  ).
        DATA(http_response_body) =  http_response->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token )
                              ).
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
        ENDLOOP.
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
        DATA(lv_response) = lo_web_http_response->get_text( ).
        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response AT ',' INTO TABLE DATA(itab).

    LOOP AT itab INTO DATA(ls_tab).

      IF sy-tabix EQ 1.
        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_INDENT' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

        "adding headers
        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
        lo_web_http_request2->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error.
            "handle exception
        ENDTRY.
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data TYPE REF TO data.
        lr_data = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data IS BOUND.
          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
          __json2abap(
            EXPORTING
              ir_input_data = <data>
            CHANGING
              cr_abap_data = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

    ENDTRY.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        IF lv_location = 'KOLKATA'.
          DATA(lo_http_destination3) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_INDENT/templates/ZPHARMACY_INDENT' ).
        ELSEIF lv_location = 'SILIGURI'.
          lo_http_destination3 =
         cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_INDENT/templates/ZPHARMACY_INDENT_SILIGURI' ).
        ENDIF.
        "create HTTP client by destination
        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

        "adding headers
        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
        lo_web_http_request3->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_SPR/ZYIPD_SPR"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    DATA lr_data2 TYPE REF TO data.
    lr_data2 = /ui2/cl_json=>generate(
  json = lv_response3
  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
).
    IF lr_data2 IS BOUND.
      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_opd>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.

**********************************************************************

**********************************************************************
    DATA(ls_output) = lo_xml_conv->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output
            iv_xdp_layout   = rs_template-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_4_PQ(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            EV_TRACE_STRING = DATA(LV_TRACE)
*            EV_PDL          = DATA(LV_PDF)
*        ).
*
*      CATCH CX_FP_ADS_UTIL.
*        "handle exception
*    ENDTRY.

    <fs_phar_indent_pdf>-attachment = lv_pdf.
    <fs_phar_indent_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_phar_indent_pdf>-indno '.PDF' INTO <fs_phar_indent_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
    ENTITY zhims_i_phar_indent_hdr
    UPDATE FIELDS ( attachment mimetype filename )
    WITH CORRESPONDING #( lt_phar_indent_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

  ENDMETHOD.


  METHOD setbed.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_indent_hdr, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_indent_hdr,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_indent_hdr,
          lv_effdate    TYPE zhims_i_phar_indent_hdr-inddat,
          lv_efftime    TYPE zhims_i_phar_indent_hdr-indtime.
    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.


    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE "ZHIMS_I_PHAR_BILL
 ENTITY zhims_i_phar_indent_hdr  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(pharbillhdr)
 FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      IF ls_pharbillhdr-inddat IS NOT INITIAL.
        lv_effdate = ls_pharbillhdr-inddat.
      ELSE.
        lv_effdate = systime_date.
      ENDIF.
      IF ls_pharbillhdr-indtime IS NOT INITIAL.
        lv_efftime = ls_pharbillhdr-indtime.
      ELSE.
        lv_efftime = systime_local.
      ENDIF.


      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-admid
                                              AND sl_no NE 3301
                                              AND fromdt LE @lv_effdate
                                              AND todt   GE @lv_effdate
      INTO  @DATA(max_slno).

      IF max_slno IS INITIAL.
        DATA lv_slno TYPE zipd_bed_item-sl_no.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-admid
        AND sl_no NE 3301
        INTO  @DATA(max_slno1).
        lv_slno = max_slno1.
      ELSE.
        lv_slno = max_slno.
      ENDIF.
      SELECT SINGLE presentbedid , changablebedid, todt FROM zipd_bed_item WHERE adm_id = @ls_pharbillhdr-admid
                                                                     AND sl_no = @lv_slno
                                                                     AND sl_no NE 3301
                                                                     INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt = lv_effdate.
        presentbed = ls_beds-changablebedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt NE lv_effdate.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_pharbillhdr-admid
      INTO @presentbed.
      ENDIF.
      SELECT SINGLE ward_desc FROM zbed_master_dtld WHERE bedid = @presentbed
      INTO @DATA(lv_department).

      MODIFY ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
      ENTITY zhims_i_phar_indent_hdr
       UPDATE
       FIELDS (  dept bedno ) WITH
         VALUE #(  (
                       %key      = ls_pharbillhdr-%key
                       %is_draft = ls_pharbillhdr-%is_draft
                       bedno     = presentbed
                       dept      = lv_department
                    %control = VALUE #(
                       dept        = if_abap_behv=>mk-on
                       bedno       = if_abap_behv=>mk-on
                      ) ) )
         MAPPED mapped_resp
         FAILED failed_resp
         REPORTED  reported_resp.
    ENDLOOP.
  ENDMETHOD.

  METHOD checkitem.
    DATA reported_patient LIKE LINE OF reported-zhims_i_phar_indent_hdr.
    DATA failed_patient LIKE LINE OF failed-zhims_i_phar_indent_hdr.

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
    ENTITY zhims_i_phar_indent_hdr  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(pharbillhdr)
    FAILED DATA(pharbillhdr_read_failed).

    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
    ENTITY zhims_i_phar_indent_hdr BY \_child  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(pharbillitem)
    FAILED DATA(pharbillitem_read_failed).

    IF pharbillitem IS INITIAL.
      reported_patient-%msg = new_message_with_text(
                                                              severity = if_abap_behv_message=>severity-error
                                                              text       = |No molecules selected. Select at least one molecule.| ).
      APPEND reported_patient TO reported-zhims_i_phar_indent_hdr.
      failed_patient-%key = pharbillhdr[ 1 ]-%key.
      APPEND failed_patient TO failed-zhims_i_phar_indent_hdr.
      CLEAR : reported_patient, failed_patient.
    ENDIF.
    LOOP AT pharbillhdr INTO DATA(ls_hdr).
      IF ls_hdr-authcheck = 'NO'.
        reported_patient-%msg = new_message_with_text(
                                                                  severity = if_abap_behv_message=>severity-error
                                                                  text       = |Cross-check the E-Medicine card and Doctor advice| ).
        APPEND reported_patient TO reported-zhims_i_phar_indent_hdr.
        failed_patient-%key = pharbillhdr[ 1 ]-%key.
        APPEND failed_patient TO failed-zhims_i_phar_indent_hdr.
        CLEAR : reported_patient, failed_patient.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
      ENTITY zhims_i_phar_indent_hdr  ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(pharbillhdr)
      FAILED DATA(pharbillhdr_read_failed).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PHARIDNT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).
      SELECT SINGLE * FROM zpharmacy_bill WHERE indentno = @ls_pharbillhdr-indno
      AND zpatient_id = @ls_pharbillhdr-paitentid
      AND zipd_patient_id = @ls_pharbillhdr-admid INTO @DATA(ls_bill).

      SELECT SINGLE * FROM zphar_indent_itm WHERE paitentid = @ls_pharbillhdr-paitentid
      AND  indno = @ls_pharbillhdr-indno
      AND  admid = @ls_pharbillhdr-admid
      INTO @DATA(indent_db).
      APPEND VALUE #(
    %tky = ls_pharbillhdr-%tky
%action-edit = COND #( WHEN ( ls_bill-med_mov_doc IS INITIAL AND ls_auth-updateflag = abap_true )
                            OR indent_db IS INITIAL
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
 %update = COND #( WHEN ( ls_bill-med_mov_doc IS INITIAL AND ls_auth-updateflag = abap_true )
                            OR indent_db IS INITIAL
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
 %delete =  COND #( WHEN ( ls_bill-med_mov_doc IS INITIAL AND ls_auth-deleteflag = abap_true )
                            OR indent_db IS INITIAL
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
%action-print_indent = COND #( WHEN ls_pharbillhdr-%is_draft = if_abap_behv=>mk-off
                                     AND ls_auth-readflag IS NOT INITIAL

                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled  )    ) TO result.


    ENDLOOP.
  ENDMETHOD.

  METHOD settime.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).
    READ ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE "ZHIMS_I_PHAR_BILL
ENTITY zhims_i_phar_indent_hdr  ALL FIELDS
WITH CORRESPONDING #( keys )
RESULT DATA(pharbillhdr)
FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      MODIFY ENTITIES OF zhims_i_phar_indent_hdr IN LOCAL MODE
      ENTITY zhims_i_phar_indent_hdr
       UPDATE
       FIELDS ( indtime ) WITH
         VALUE #(  (
                       %key      = ls_pharbillhdr-%key
                       %is_draft = ls_pharbillhdr-%is_draft

                       indtime   = systime_local

                    %control = VALUE #(

                       indtime     = if_abap_behv=>mk-on

                      ) ) )
         MAPPED DATA(mapped_resp)
         FAILED DATA(failed_resp)
         REPORTED DATA(reported_resp).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARIDNT'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.


ENDCLASS.

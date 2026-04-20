CLASS lhc_zhims_i_doc_fees_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS docfees FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_doc_fees_item~docfees.

ENDCLASS.

CLASS lhc_zhims_i_doc_fees_item IMPLEMENTATION.

  METHOD docfees.
    DATA: lv_gross TYPE zamount,
          lv_tds   TYPE zamount,
          lv_net   TYPE zamount.
    READ ENTITIES OF zhims_i_doc_fees_hd IN LOCAL MODE
     ENTITY zhims_i_doc_fees_hd BY \_feesitem
     ALL FIELDS WITH
     CORRESPONDING #( keys )
     RESULT DATA(it_fess).


    LOOP AT it_fess INTO DATA(ls_item).

      lv_gross = ( ls_item-billcharge * ls_item-docqty ) + ls_item-device .
      lv_tds   = ( lv_gross * ( 10 / 100 ) ).
      lv_net   = lv_gross - lv_tds.

      MODIFY ENTITY IN LOCAL MODE zhims_i_doc_fees_item
         UPDATE FIELDS ( grossamt tds netamt )
         WITH VALUE #( ( %key = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         grossamt = lv_gross
                         tds = lv_tds
                         netamt = lv_net
                     %control = VALUE #(
                    grossamt = if_abap_behv=>mk-on
                    tds      = if_abap_behv=>mk-on
                    netamt   = if_abap_behv=>mk-on
                   ) ) ) .
      CLEAR: lv_gross, lv_tds, lv_net, ls_item.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zhims_i_doc_fees_hd DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_doc_fees_hd IMPLEMENTATION.

  METHOD save_modified.

    DATA : lt_final        TYPE STANDARD TABLE OF zcl_doctor_accounting_02=>ty_zdoc_fees_item,
           lt_docfees_item TYPE STANDARD TABLE OF zdoc_fees_item,
           ls_docfees_item TYPE zdoc_fees_item,
           lt_docfees_hd   TYPE STANDARD TABLE OF zdoc_fees_hd,
           ls_docfees_hd   TYPE zdoc_fees_hd.
    DATA(obj_doc) = NEW zcl_doctor_accounting_02(  ).

    IF create-zhims_i_doc_fees_hd IS NOT INITIAL.
      LOOP AT create-zhims_i_doc_fees_hd INTO DATA(ls_crt).
        ls_docfees_hd-uuid       = ls_crt-uuid     .
        ls_docfees_hd-fromdate   = ls_crt-fromdate .
        ls_docfees_hd-todate     = ls_crt-todate   .
        ls_docfees_hd-opdflag    = ls_crt-opdflag  .
        ls_docfees_hd-ipdflag    = ls_crt-ipdflag  .
        APPEND ls_docfees_hd TO lt_docfees_hd.
        CLEAR : ls_docfees_hd.
      ENDLOOP.
    ELSEIF update-zhims_i_doc_fees_hd IS NOT INITIAL.
      LOOP AT update-zhims_i_doc_fees_hd INTO DATA(ls_upd).
        ls_docfees_hd-uuid     = ls_upd-uuid    .
        ls_docfees_hd-fromdate = ls_upd-fromdate.
        ls_docfees_hd-todate   = ls_upd-todate  .
        ls_docfees_hd-opdflag  = ls_upd-opdflag  .
        ls_docfees_hd-ipdflag  = ls_upd-ipdflag  .
        APPEND ls_docfees_hd TO lt_docfees_hd.
        CLEAR : ls_docfees_hd.
      ENDLOOP.
    ENDIF.
    LOOP AT lt_docfees_hd INTO DATA(ls_hd).
      lt_final = obj_doc->doc_account_handler(
                           fromdate        = ls_hd-fromdate
                            todate         = ls_hd-todate
                            opdflag        = ls_hd-opdflag
                            ipdflag        = ls_hd-ipdflag ).
      SELECT MAX( slno ) FROM  zdoc_fees_item WHERE uuid =  @ls_hd-uuid INTO @DATA(lv_slno) .
      LOOP AT lt_final ASSIGNING FIELD-SYMBOL(<ls_final>) .
        lv_slno += 1.
        <ls_final>-uuid = ls_hd-uuid.
        <ls_final>-slno = lv_slno.
      ENDLOOP.
    ENDLOOP.
    MOVE-CORRESPONDING lt_final TO lt_docfees_item.
    MODIFY zdoc_fees_item FROM TABLE @lt_docfees_item.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_doc_fees_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_doc_fees_hd RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_doc_fees_hd RESULT result.
    METHODS flags FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_doc_fees_hd~flags.

ENDCLASS.

CLASS lhc_zhims_i_doc_fees_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD flags.
    DATA reported_patient LIKE LINE OF reported-zhims_i_doc_fees_hd.
    DATA failed_patient LIKE LINE OF failed-zhims_i_doc_fees_hd.
    READ ENTITIES OF zhims_i_doc_fees_hd IN LOCAL MODE
       ENTITY zhims_i_doc_fees_hd
       ALL FIELDS WITH
       CORRESPONDING #( keys )
       RESULT DATA(it_head).

    LOOP AT it_head INTO DATA(wa_head).
      IF wa_head-ipdflag IS INITIAL AND wa_head-opdflag IS INITIAL.
        failed_patient-%key = wa_head-%key.
        APPEND failed_patient TO failed-zhims_i_doc_fees_hd.
        reported_patient-%msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = |Please select IPD or OPD or Both| ).
        APPEND reported_patient  TO reported-zhims_i_doc_fees_hd.
        CLEAR: reported_patient.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

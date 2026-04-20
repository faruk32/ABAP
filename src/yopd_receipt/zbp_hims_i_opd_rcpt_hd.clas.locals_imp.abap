CLASS lhc_zhims_i_opd_rcpt_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS calculateNetAmt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR ZHIMS_I_OPD_RCPT_ITEM~calculateNetAmt.

ENDCLASS.

CLASS lhc_zhims_i_opd_rcpt_item IMPLEMENTATION.

  METHOD calculateNetAmt.
  MODIFY ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt_hd
    EXECUTE recaldue
    FROM CORRESPONDING #( keys ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_rcpt_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 700000000,
               c_max TYPE i VALUE 799999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_opd_rcpt_hd RESULT result.
    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_rcpt_hd~sys_fields.
    METHODS recaldue FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_rcpt_hd~recaldue.

*    METHODS calculatenetamt FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zhims_i_opd_rcpt_hd~calculatenetamt.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_rcpt_hd.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_rcpt_hd\_child.

ENDCLASS.

CLASS lhc_zhims_i_opd_rcpt_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zopd_rcpt_hd FIELDS MAX( receiptno ) INTO @DATA(id_max).
    SELECT SINGLE FROM zopd_rcpt_hd_dt FIELDS MAX( receiptno ) INTO @DATA(id_max1).
    IF id_max IS INITIAL.
      id_max = c_min.
    ELSE.
      IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
        id_max = id_max1.
        id_max += 1.
      ELSE.
        id_max += 1.
      ENDIF.
    ENDIF.
    LOOP AT entities INTO DATA(entity).
      entity-receiptno = id_max.
      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_opd_rcpt_hd.
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT receiptno AS rec_no, slno AS slno FROM zopd_rcpt_item
FOR ALL ENTRIES IN @entities
WHERE receiptno = @entities-receiptno
 INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE rec_no = @ls_final_key-receiptno
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).
        SELECT SINGLE slno FROM zopd_rcpt_itm_dt
        WHERE receiptno EQ @ls_final_key-receiptno
        INTO @DATA(lv_itemtemp).
        IF lv_itemtemp IS NOT INITIAL.
          IF lv_itemno = lv_itemtemp .
            lv_itemno += 1.
          ELSE.
            lv_itemno += 2.
          ENDIF.
        ELSE.
          lv_itemno += 1.
        ENDIF.
        ls_item-slno = lv_itemno.
        ls_item-receiptno = ls_final_key-receiptno.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_opd_rcpt_item.

      ENDLOOP.


    ENDLOOP.


  ENDMETHOD.

  METHOD sys_fields.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_opd_rcpt_hd,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_opd_rcpt_hd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_opd_rcpt_hd.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).


    READ ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt_hd  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(opd_rcpt)
     FAILED DATA(opd_rcpt_read_failed).


    MODIFY ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
   ENTITY zhims_i_opd_rcpt_hd

   UPDATE
   FIELDS ( paydate paytime ) WITH
     VALUE #( FOR rcpt IN opd_rcpt (

                   %key = rcpt-%key
                   %is_draft = rcpt-%is_draft

                   paydate = sys_date
                   paytime = systime_local

                %control = VALUE #(

                   paydate    = if_abap_behv=>mk-on
                   paytime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.
  ENDMETHOD.

  METHOD recaldue.
   TYPES: BEGIN OF ty_total,
             receipt  TYPE zhims_i_opd_rcpt_hd-Receamount,
             due      TYPE zhims_i_opd_rcpt_hd-Dueamount,
             cuky     TYPE zhims_i_opd_rcpt_hd-Cuky,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .

    DATA: lv_receipt  TYPE zhims_i_opd_rcpt_hd-Receamount,
          lv_due      TYPE zhims_i_opd_rcpt_hd-Dueamount,
          lv_cuky     TYPE zhims_i_opd_rcpt_hd-Cuky.

*    DATA temp_keys LIKE keys.
*    IF keys[ 1 ]-payer IS INITIAL.
*      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = keys[ 1 ]-%is_draft opd_bill = keys[ 1 ]-opd_bill payer = keys[ 2 ]-payer ) ).
*    ELSE.
*      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 1 ]-payer ) ).
*    ENDIF.

    READ ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt_hd
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_rcpt).

    READ ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt_hd BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_rcpt )
    RESULT DATA(it_item).


    CLEAR : lt_total.

    LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_rcpt>).
*
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>)
                                 USING KEY entity
                                 WHERE Billno = <wa_rcpt>-Billno
                                 AND Receiptno = <wa_rcpt>-Receiptno.

        APPEND VALUE #( receipt =  <wa_item>-Opdamount  )
        TO lt_total.

      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_receipt  += <ls_total>-receipt.
        .

      ENDLOOP.
        <wa_rcpt>-Receamount = lv_receipt.
        <wa_rcpt>-Dueamount = <wa_rcpt>-Billamount - <wa_rcpt>-Receamount.



      MODIFY ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
      ENTITY zhims_i_opd_rcpt_hd
      UPDATE FIELDS ( Receamount Dueamount )
      WITH CORRESPONDING #( it_rcpt ).
      clear : lv_receipt.

    ENDLOOP.
  ENDMETHOD.

*  METHOD calculateNetAmt.
*  MODIFY ENTITIES OF zhims_i_opd_rcpt_hd IN LOCAL MODE
*    ENTITY zhims_i_opd_rcpt_hd
*    EXECUTE recaldue
*    FROM CORRESPONDING #( keys ).
*  ENDMETHOD.
*
ENDCLASS.

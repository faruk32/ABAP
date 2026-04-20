CLASS lhc_zhims_i_cafeteria_rcpt DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS calculatereceptamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_cafeteria_rcpt~calculatereceptamt.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_cafeteria_rcpt RESULT result.
    METHODS systemdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_cafeteria_rcpt~systemdate.

ENDCLASS.

CLASS lhc_zhims_i_cafeteria_rcpt IMPLEMENTATION.

  METHOD calculatereceptamt.
    MODIFY ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
       ENTITY zhims_i_cafeteria_hd
       EXECUTE calculate_net_amount
       FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_hd BY \_rcpt ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(rcpt_data).
    LOOP AT rcpt_data INTO DATA(ls_rcpt_data).

      APPEND VALUE #( %tky = ls_rcpt_data-%tky
      %field-docno = COND #( WHEN ls_rcpt_data-paymentmode = 'CASH'
                             THEN if_abap_behv=>fc-f-read_only
                             ELSE if_abap_behv=>fc-f-mandatory )

       ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD systemdate.
    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
     ENTITY zhims_i_cafeteria_hd BY \_rcpt ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(rcpt_data).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    MODIFY ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_rcpt UPDATE FIELDS ( rcptdate )
    WITH VALUE #( FOR ls_rcpt IN rcpt_data  (
                    %tky = ls_rcpt-%tky
                    rcptdate = sys_date

                    %control = VALUE #(
                    rcptdate = if_abap_behv=>mk-on

                     ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_cafeteria_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_cafeteria_item~calculatenetamt.
    METHODS netamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_cafeteria_item~netamount.
    METHODS rateclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_cafeteria_item~rateclassify.

ENDCLASS.

CLASS lhc_zhims_i_cafeteria_item IMPLEMENTATION.

  METHOD calculatenetamt.

    MODIFY ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
     ENTITY zhims_i_cafeteria_hd
     EXECUTE calculate_net_amount
     FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD netamount.

    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
  ENTITY zhims_i_cafeteria_hd BY \_item
  ALL FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_items).
    DATA: lv_total_amt TYPE  zamount,
          lv_disc      TYPE zamount.
*          lv_cuky      TYPE c LENGTH 3 VALUE 'INR'.

    LOOP AT it_items INTO DATA(ls_item).
      IF ls_item-qty IS NOT INITIAL.
        lv_total_amt = ( ls_item-rate * ls_item-qty ) .
      ELSE.
        ls_item-qty = 1.
        lv_total_amt = ( ls_item-rate * 1 ).
      ENDIF.
      lv_disc = ( lv_total_amt * ( ls_item-disc / 100 ) ).
      ls_item-price = lv_total_amt - lv_disc.

      MODIFY ENTITY IN LOCAL MODE zhims_i_cafeteria_item
         UPDATE FIELDS ( price  )
         WITH VALUE #( ( %key      = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         price     = ls_item-price
*                         qty       = ls_item-qty
*                         cukyfield = lv_cuky
                     %control = VALUE #(
                    price     = if_abap_behv=>mk-on
*                    qty       = if_abap_behv=>mk-on
*                    cukyfield = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD rateclassify.
    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
   ENTITY zhims_i_cafeteria_hd BY \_item
   ALL FIELDS
   WITH CORRESPONDING #( keys )
   RESULT DATA(it_items).

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    DATA :  lv_cuky      TYPE c LENGTH 3 VALUE 'INR'.
    LOOP AT it_items INTO DATA(ls_item).
      IF ls_item-qty IS NOT INITIAL.
        ls_item-qty = ls_item-qty.
      ELSE.
        ls_item-qty = 1.
      ENDIF.

      MODIFY ENTITY IN LOCAL MODE zhims_i_cafeteria_item
         UPDATE FIELDS ( qty rate cukyfield systime   )
         WITH VALUE #( ( %key        = ls_item-%key
                         %is_draft   = ls_item-%is_draft
                         rate        = ls_item-rate
                         qty         = ls_item-qty
                         systime     = systime_local
                         cukyfield   = lv_cuky
                          %control   = VALUE #(
                         rate        = if_abap_behv=>mk-on
                         qty         = if_abap_behv=>mk-on
                         cukyfield   = if_abap_behv=>mk-on
                         systime     = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_cafeteria_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 100000000,
               c_max  TYPE i VALUE 999999999,
               c_code TYPE c LENGTH 4 VALUE 'CAFE'.


    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_cafeteria_hd RESULT result.
    METHODS calculate_net_amount FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_cafeteria_hd~calculate_net_amount.

    METHODS sys_date_time FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_cafeteria_hd~sys_date_time.

    METHODS check_rcpt_amount FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_cafeteria_hd~check_rcpt_amount.
    METHODS printcupon FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_cafeteria_hd~printcupon.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_cafeteria_hd.

    METHODS earlynumbering_cba_item FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_cafeteria_hd\_item.

    METHODS earlynumbering_cba_rcpt FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_cafeteria_hd\_rcpt.


ENDCLASS.

CLASS lhc_zhims_i_cafeteria_hd IMPLEMENTATION.


  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE MAX( cupon ) FROM zcafe_hd  INTO @DATA(max_cupon).
    SELECT SINGLE MAX( cupon ) FROM zcafe_hd_d INTO @DATA(max_cupon_dt).
    DATA(id_max) = CONV i( max_cupon+4(14) ).
    DATA(id_max1) = CONV i( max_cupon_dt+4(14) ).

    DATA it_cafeteria TYPE STANDARD TABLE OF zcafe_hd.
    LOOP AT entities INTO DATA(entity).

      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSEIF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
        id_max = id_max1.
        id_max += 1.
      ELSE.
        id_max += 1.
      ENDIF.

      IF entity-%is_draft = if_abap_behv=>mk-on.
        entity-cupon = |{ c_code }|  && |{ id_max }| .
        APPEND VALUE #( %cid = entity-%cid  %is_draft = entity-%is_draft %key = entity-%key )
        TO mapped-zhims_i_cafeteria_hd.

      ELSE.

        DATA: lv_object TYPE c LENGTH 10  VALUE  'ZCAF_CUPON'.
        DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
        DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
              lv_year     TYPE n LENGTH 4 VALUE 2025.

        DATA: lv_number            TYPE n LENGTH 20,
              lv_returned_quantity TYPE n LENGTH 20.

        TRY.

            DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).

            lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
                                                                                   iv_interval          = lv_interval
                                                                                   iv_quantity          = lv_quantity
                                                                         IMPORTING ev_number            = lv_number
                                                                                   ev_returned_quantity = lv_returned_quantity
                                                                                  ).
            SHIFT  lv_number LEFT DELETING LEADING '0'.
            entity-cupon = |{ c_code }|  && |{ lv_number }| .
            APPEND VALUE #( %cid = entity-%cid  %is_draft = entity-%is_draft %key = entity-%key )
            TO mapped-zhims_i_cafeteria_hd.

          CATCH cx_number_ranges INTO DATA(lr_error).

        ENDTRY.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_item.

    SELECT cupon,  itemno  FROM zcafe_item_d
    FOR ALL ENTRIES IN @entities
    WHERE cupon = @entities-cupon
     INTO TABLE @DATA(lt_tab_draft).

    SELECT cupon,  itemno  FROM zcafe_item
    FOR ALL ENTRIES IN @entities
    WHERE cupon = @entities-cupon
   INTO TABLE @DATA(lt_tab_db).

    DATA lv_itemno TYPE zcafe_item-itemno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      IF lt_tab_db IS NOT INITIAL.
        SELECT MAX( itemno ) FROM @lt_tab_db AS itemkeys
           WHERE cupon = @ls_final_key-cupon
           INTO @DATA(lv_itemno_db) .

      ELSEIF lt_tab_draft IS NOT INITIAL.
        SELECT MAX( itemno ) FROM @lt_tab_draft AS itemkeys
        WHERE  cupon = @ls_final_key-cupon
        INTO @DATA(lv_itemno_draft) .
      ENDIF.

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          IF lv_itemno_draft IS NOT INITIAL AND lv_itemno_draft GT lv_itemno_db .
            lv_itemno = lv_itemno_draft + 1.
          ELSE.
            lv_itemno = lv_itemno_db + 1.
          ENDIF.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-itemno = lv_itemno.
        ls_item-cupon = ls_final_key-cupon.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_cafeteria_item.

      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_cba_rcpt.

    SELECT cupon,  itemno  FROM zcafe_rcpt_d
    FOR ALL ENTRIES IN @entities
    WHERE cupon = @entities-cupon
     INTO TABLE @DATA(lt_tab_draft).

*    IF lt_tab_draft IS INITIAL.

    SELECT cupon,  itemno  FROM zcafe_rcpt
    FOR ALL ENTRIES IN @entities
    WHERE cupon = @entities-cupon
   INTO TABLE @DATA(lt_tab_db).

*    ENDIF.
    DATA lv_itemno TYPE zcafe_item-itemno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      IF lt_tab_db IS NOT INITIAL.
        SELECT MAX( itemno ) FROM @lt_tab_db AS itemkeys
           WHERE cupon = @ls_final_key-cupon
           INTO @DATA(lv_itemno_db) .

      ELSEIF lt_tab_draft IS NOT INITIAL.
        SELECT MAX( itemno ) FROM @lt_tab_draft AS itemkeys
        WHERE  cupon = @ls_final_key-cupon
        INTO @DATA(lv_itemno_draft) .
      ENDIF.

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          IF lv_itemno_draft IS NOT INITIAL AND lv_itemno_draft GT lv_itemno_db .
            lv_itemno = lv_itemno_draft + 1.
          ELSE.
            lv_itemno = lv_itemno_db + 1.
          ENDIF.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-itemno = lv_itemno.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_cafeteria_rcpt.

      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD calculate_net_amount.

    TYPES: BEGIN OF ty_total,
             netprice  TYPE zhims_i_opd_bill-net_amount,
             discprice TYPE zhims_i_opd_bill-discount,
             receipt   TYPE zhims_i_opd_bill-due_amount,
             cuky      TYPE zhims_i_opd_bill-cuky_field,
           END OF ty_total.
    DATA : lt_total TYPE TABLE OF ty_total .
    DATA : lv_disc_child TYPE zamount.
    DATA : lv_netprice_child TYPE zamount.
    DATA : lv_netprice   TYPE zamount,
           lv_discprice  TYPE zamount,
           lv_grossprice TYPE zamount,
           lv_cuky       TYPE zamount,
           lv_rcpt       TYPE zamount.

    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_hd
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_cafe).

    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_hd BY \_item
    ALL FIELDS
    WITH CORRESPONDING #( it_cafe )
    RESULT DATA(it_item).

    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_hd BY \_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( it_cafe )
    RESULT DATA(it_rcpt).


    LOOP AT it_cafe ASSIGNING FIELD-SYMBOL(<wa_cafe>).

*
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>)
                                 USING KEY entity
                                 WHERE cupon = <wa_cafe>-cupon
                                .
        IF <wa_item>-disc IS NOT INITIAL.
          lv_disc_child   = ( (  <wa_item>-rate * <wa_item>-qty ) * ( <wa_item>-disc / 100 ) ).
          lv_netprice_child = (  <wa_item>-rate * <wa_item>-qty ) - lv_disc_child.
        ELSE.
          lv_netprice_child =  <wa_item>-rate * <wa_item>-qty .
        ENDIF.
        APPEND VALUE #(   netprice = lv_netprice_child
                          discprice = lv_disc_child
                          cuky = <wa_item>-cukyfield
                          )
        TO lt_total.
        CLEAR : lv_netprice_child, lv_disc_child.
      ENDLOOP.

      LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_rcpt>)
                                       USING KEY entity
                                       WHERE cupon = <wa_cafe>-cupon.
        APPEND VALUE #( receipt =  <wa_rcpt>-payamount  )
        TO lt_total.

      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netprice  += <ls_total>-netprice.
        lv_discprice += <ls_total>-discprice.
        lv_rcpt      += <ls_total>-receipt.
        <wa_cafe>-cukyfield = 'INR'.

      ENDLOOP.
      <wa_cafe>-totalamount  = lv_netprice.
      <wa_cafe>-discount = lv_discprice. "+ lv_hdr_disamt.
      <wa_cafe>-grossamount = <wa_cafe>-totalamount  + <wa_cafe>-discount.
      <wa_cafe>-rcptamount = lv_rcpt.

**********************************************************************

**********************************************************************
      MODIFY ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
      ENTITY zhims_i_cafeteria_hd
      UPDATE FIELDS ( totalamount discount grossamount rcptamount cukyfield )
      WITH CORRESPONDING #( it_cafe ).

      CLEAR : lv_netprice, lv_discprice.

    ENDLOOP.
  ENDMETHOD.

  METHOD sys_date_time.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    DATA cuky TYPE c LENGTH 3 VALUE 'INR'.

    READ ENTITIES OF zhims_i_cafeteria_hd
    IN LOCAL MODE ENTITY zhims_i_cafeteria_hd
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_cafe).

    MODIFY ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_hd UPDATE FIELDS ( systemdate systemtime cukyfield )
    WITH VALUE #( FOR ls_hd IN it_cafe  (
                    %tky = ls_hd-%tky
                    systemdate = sys_date
                    systemtime = systime_local
                    cukyfield  = cuky
                    %control = VALUE #(
                    systemdate = if_abap_behv=>mk-on
                    systemtime = if_abap_behv=>mk-on
                    cukyfield  = if_abap_behv=>mk-on
                     ) ) ).

  ENDMETHOD.

  METHOD check_rcpt_amount.

    DATA reported_patient LIKE LINE OF reported-zhims_i_cafeteria_hd.
    DATA failed_patient LIKE LINE OF failed-zhims_i_cafeteria_hd.
    DATA lv_amount TYPE zhims_i_cafeteria_hd-totalamount.

    READ ENTITIES OF zhims_i_cafeteria_hd IN LOCAL MODE
    ENTITY zhims_i_cafeteria_hd
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT entities INTO DATA(entity).

      lv_amount = entity-totalamount.
      IF entity-rcptamount GT lv_amount.
        failed_patient-%key = entity-%key.
        reported_patient-%element-rcptamount = if_abap_behv=>mk-on.
        error_name =  entity-rcptamount.

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |RCPT_AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Receipt Amount { entity-rcptamount } is grater than bill amount| ).
        APPEND reported_patient  TO reported-zhims_i_cafeteria_hd.
        CLEAR: reported_patient.
        APPEND failed_patient TO failed-zhims_i_cafeteria_hd.
        CLEAR: failed_patient.
      ENDIF.
      CLEAR lv_amount.
      IF entity-totalamount = 0.
        failed_patient-%key = entity-%key.
        reported_patient-%element-rcptamount = if_abap_behv=>mk-on.
        error_name =  entity-rcptamount.

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |NET_AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Net Amount is 0| ).
        APPEND reported_patient  TO reported-zhims_i_cafeteria_hd.
        CLEAR: reported_patient.
        APPEND failed_patient TO failed-zhims_i_cafeteria_hd.
        CLEAR: failed_patient.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD printcupon.
  ENDMETHOD.

ENDCLASS.

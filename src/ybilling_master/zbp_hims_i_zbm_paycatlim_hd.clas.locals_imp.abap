CLASS lhc_zhims_i_zbm_paycatlim_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_paycatlim_hd RESULT result.
    METHODS setvaliddate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zbm_paycatlim_hd~setvaliddate.
    METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_paycatlim_hd\_child .

ENDCLASS.

CLASS lhc_zhims_i_zbm_paycatlim_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.
  METHOD earlynumbering_child.

* SELECT itemno AS itemno, payer AS payer, payercat AS payercat FROM zbm_paycatlim_i
*    FOR ALL ENTRIES IN @entities
*    WHERE payer = @entities-payer
*    AND payercat = @entities-payercat
*     INTO TABLE @DATA(lt_tab).
*
*    DATA(lt_final_keys) = entities.
*
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
*       WHERE payer = @ls_final_key-payer
*       AND payercat = @ls_final_key-payercat
*       INTO @DATA(lv_itemno).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        SELECT SINGLE itemno FROM zbm_paycatli_idt
*        WHERE payer = @ls_final_key-payer
*        AND payercat = @ls_final_key-payercat
*        INTO @DATA(lv_itemtemp).
*        IF lv_itemtemp IS NOT INITIAL.
*          IF lv_itemno = lv_itemtemp .
*            lv_itemno += 1.
*          ELSE.
*            lv_itemno += 1.
*          ENDIF.
*        ELSE.
*          lv_itemno += 1.
*        ENDIF.
*        ls_item-itemno = lv_itemno.
*        ls_item-payer = ls_final_key-payer.
*        ls_item-payercat = ls_final_key-payercat.
*        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key )  TO mapped-zhims_i_zbm_paycatlim_i.
*
*      ENDLOOP.
*
*
*    ENDLOOP.

 SELECT itemno AS itemno, payer AS payer , payercat as payercat FROM zbm_paycatli_idt
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer
  AND payercat = @entities-Payercat

   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer
        AND payercat = @ls_final_key-Payercat

       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.
        ls_item-Payercat = ls_final_key-Payercat.


        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_paycatlim_i.

      ENDLOOP.


    ENDLOOP.


  ENDMETHOD.

  METHOD setvaliddate.
    DATA :mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_paycatlim_hd, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_paycatlim_hd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_paycatlim_hd.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_zbm_paycatlim_hd IN LOCAL MODE
 ENTITY zhims_i_zbm_paycatlim_hd  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(payers)
 FAILED DATA(read_failed).
*  data(temp) = |RAJIB| & |SHAIKH|.

    MODIFY ENTITIES OF zhims_i_zbm_paycatlim_hd IN LOCAL MODE
   ENTITY zhims_i_zbm_paycatlim_hd

 UPDATE
 FIELDS ( fromdt todt  ) WITH
   VALUE #(  FOR payer  IN payers (
                 %key     = payer-%key
                 %is_draft = payer-%is_draft
                 payercat = payer-payercat
                 payer = payer-payer
                 fromdt = valid_from
                 todt   = valid_to

              %control = VALUE #(
*                    payer    = if_abap_behv=>mk-on
*                    Payercat = if_abap_behv=>mk-on
                 fromdt    = if_abap_behv=>mk-on
                 todt      = if_abap_behv=>mk-on

                ) ) )
   MAPPED mapped_resp
   FAILED failed_resp
   REPORTED  reported_resp.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zbm_paycatsup DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_paycatsup RESULT result.
    METHODS setvaliddate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zbm_paycatsup~setvaliddate.
    METHODS earlynumbering_mgitm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_paycatsup\_mgitm .
    METHODS earlynumbering_ptitm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_paycatsup\_ptitm .
    METHODS earlynumbering_spitm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_paycatsup\_spitm .
ENDCLASS.

CLASS lhc_zhims_i_zbm_paycatsup IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_mgitm.

  SELECT itemno AS itemno, payer AS payer, payercat as payercat FROM zbm_paycatsup_md
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer
  AND payercat = @entities-payercat
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer
       AND payercat = @ls_final_key-payercat
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.
        ls_item-Payercat = ls_final_key-Payercat.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_zbm_paycatsup_mg.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_ptitm.
  SELECT itemno AS itemno, payer AS payer, payercat as payercat FROM zbm_paycatsup_pd
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer
  AND payercat = @entities-payercat
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer
       AND payercat = @ls_final_key-payercat
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.
        ls_item-Payercat = ls_final_key-Payercat.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_zbm_paycatsup_pt.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_spitm.
  SELECT itemno AS itemno, payer AS payer, payercat as payercat FROM zbm_paycatsup_sd
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer
  AND payercat = @entities-payercat
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer
       AND payercat = @ls_final_key-payercat
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.
        ls_item-Payercat = ls_final_key-Payercat.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_paycatsup_sp.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

    METHOD setvaliddate.
    DATA :mapped_resp   TYPE RESPONSE FOR MAPPED ZHIMS_I_ZBM_PAYCATSUP, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED ZHIMS_I_ZBM_PAYCATSUP,
          reported_resp TYPE RESPONSE FOR REPORTED ZHIMS_I_ZBM_PAYCATSUP.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF ZHIMS_I_ZBM_PAYCATSUP IN LOCAL MODE
 ENTITY ZHIMS_I_ZBM_PAYCATSUP  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(payers)
 FAILED DATA(read_failed).


    MODIFY ENTITIES OF ZHIMS_I_ZBM_PAYCATSUP IN LOCAL MODE
   ENTITY ZHIMS_I_ZBM_PAYCATSUP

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

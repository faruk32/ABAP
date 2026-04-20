CLASS lhc_zhims_i_zbm_payrastr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_payrastr RESULT result.
    METHODS setvaliddate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zbm_payrastr~setvaliddate.
      METHODS earlynumbering_bhitm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_payrastr\_bhitm .
    METHODS earlynumbering_bshitm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_payrastr\_bshitm .
    METHODS earlynumbering_sditm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_payrastr\_sditm .

ENDCLASS.

CLASS lhc_zhims_i_zbm_payrastr IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.



  METHOD earlynumbering_bhitm.
     SELECT itemno AS itemno, payer AS payer FROM zbm_payrastr_bdt
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer

   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer

       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_payrastr_bh.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_bshitm.
   SELECT itemno AS itemno, payer AS payer FROM zbm_payrastr_shd
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer

   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer

       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.

        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_payrastr_bsh.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_sditm.
   SELECT itemno AS itemno, payer AS payer FROM zbm_payrastr_sdt
  FOR ALL ENTRIES IN @entities
  WHERE payer = @entities-payer

   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payer = @ls_final_key-payer

       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-Payer = ls_final_key-Payer.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_payrastr_sd.

      ENDLOOP.


    ENDLOOP.

  ENDMETHOD.

      METHOD setvaliddate.
    DATA :mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_payrastr, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_payrastr,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_payrastr.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_zbm_payrastr IN LOCAL MODE
 ENTITY zhims_i_zbm_payrastr  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(payers)
 FAILED DATA(read_failed).


    MODIFY ENTITIES OF zhims_i_zbm_payrastr IN LOCAL MODE
   ENTITY zhims_i_zbm_payrastr

 UPDATE
 FIELDS ( fromdt todt  ) WITH
   VALUE #(  FOR payer  IN payers (
                 %key     = payer-%key
                 %is_draft = payer-%is_draft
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

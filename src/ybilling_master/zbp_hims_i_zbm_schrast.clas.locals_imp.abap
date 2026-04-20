CLASS lhc_zhims_i_zbm_schrast DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_schrast RESULT result.
    METHODS setvaliddate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zbm_schrast~setvaliddate.

    METHODS earlynumbering_bhditm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_schrast\_bhditm .
    METHODS earlynumbering_sditm FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_schrast\_sditm .

ENDCLASS.

CLASS lhc_zhims_i_zbm_schrast IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_bhditm.
 SELECT itemno AS itemno, payer AS payer , payercat as payercat, schemerttyp as schemerttyp FROM zbm_schrast_bdt
  FOR ALL ENTRIES IN @entities
WHERE payercat = @entities-Payercat
  AND schemerttyp = @entities-Schemerttyp
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payercat = @ls_final_key-Payercat
       AND schemerttyp = @ls_final_key-Schemerttyp
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.

        ls_item-Payercat = ls_final_key-Payercat.
        ls_item-Schemerttyp = ls_final_key-Schemerttyp.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_schrast_bhd.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_sditm.
SELECT itemno AS itemno, payer AS payer , payercat as payercat, schemerttyp as schemerttyp FROM zbm_schrast_sdt
  FOR ALL ENTRIES IN @entities
  WHERE payercat = @entities-Payercat
  AND schemerttyp = @entities-Schemerttyp
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE payercat = @ls_final_key-Payercat
       AND schemerttyp = @ls_final_key-Schemerttyp
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.

        ls_item-Payercat = ls_final_key-Payercat.
        ls_item-Schemerttyp = ls_final_key-Schemerttyp.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft   %key = ls_item-%key ) TO mapped-zhims_i_zbm_schrast_sd.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD setValidDate.
   DATA :mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_schrast, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_schrast,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_schrast.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_zbm_schrast IN LOCAL MODE
 ENTITY zhims_i_zbm_schrast  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(payers)
 FAILED DATA(read_failed).
*  data(temp) = |RAJIB| & |SHAIKH|.

    MODIFY ENTITIES OF zhims_i_zbm_schrast IN LOCAL MODE
   ENTITY zhims_i_zbm_schrast

 UPDATE
 FIELDS ( fromdt todt  ) WITH
   VALUE #(  FOR payer  IN payers (

                 %key     = payer-%key
                 %is_draft = payer-%is_draft
                 Schemerttyp = payer-Schemerttyp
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

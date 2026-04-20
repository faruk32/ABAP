CLASS lhc_zhims_i_zbm_schm DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_schm RESULT result.
    METHODS setvaliddate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zbm_schm~setvaliddate.
    METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_schm\_child .


ENDCLASS.

CLASS lhc_zhims_i_zbm_schm IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_child.
 SELECT itemno AS itemno, scheme as scheme FROM zbm_schm_item_dt
  FOR ALL ENTRIES IN @entities
  WHERE scheme = @entities-scheme

   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE scheme = @ls_final_key-scheme
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-scheme = ls_final_key-scheme.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft   %key  = ls_item-%key )  TO mapped-zhims_i_zbm_schm_item.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD setValidDate.
        DATA :mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_schm, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_schm,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_schm.
    DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_zbm_schm IN LOCAL MODE
 ENTITY zhims_i_zbm_schm  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(schemes)
 FAILED DATA(read_failed).


    MODIFY ENTITIES OF zhims_i_zbm_schm IN LOCAL MODE
   ENTITY zhims_i_zbm_schm

 UPDATE
 FIELDS ( fromdt todt  ) WITH
   VALUE #(  FOR scheme  IN schemes (
                 %key     = scheme-%key
                 %is_draft = scheme-%is_draft
                 scheme = scheme-scheme
                 fromdt = valid_from
                 todt   = valid_to

              %control = VALUE #(

                 fromdt    = if_abap_behv=>mk-on
                 todt      = if_abap_behv=>mk-on

                ) ) )
   MAPPED mapped_resp
   FAILED failed_resp
   REPORTED  reported_resp.
  ENDMETHOD.

ENDCLASS.

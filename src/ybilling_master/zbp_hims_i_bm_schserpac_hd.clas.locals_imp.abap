CLASS lhc_ZHIMS_I_BM_SCHSERPAC_HD DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_bm_schserpac_hd RESULT result.

    METHODS set_valid_date FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_bm_schserpac_hd~set_valid_date.

       METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_bm_schserpac_hd\_child.

ENDCLASS.

CLASS lhc_ZHIMS_I_BM_SCHSERPAC_HD IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  method earlynumbering_child.

 SELECT item AS itemno, serpack AS serpack, schrtty AS schrtty FROM zbm_schser_i_dt
  FOR ALL ENTRIES IN @entities
  WHERE serpack = @entities-Serpack
  AND schrtty = @entities-Schrtty
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*     IF ls_final_key-%is_draft = abap_false.

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE serpack = @ls_final_key-Serpack
       AND schrtty = @ls_final_key-Schrtty
       INTO @DATA(lv_slno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_slno += 1.
        ls_item-item = lv_slno.
        ls_item-Serpack = ls_final_key-Serpack.
        ls_item-Schrtty = ls_final_key-Schrtty.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key )
        TO mapped-zhims_i_bm_schserpac_item.

      ENDLOOP.
*      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD set_valid_date.

   DATA:  mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_bm_schserpac_hd, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_bm_schserpac_hd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_bm_schserpac_hd.


   DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_bm_schserpac_hd IN LOCAL MODE
 ENTITY zhims_i_bm_schserpac_hd  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(serpacks)
 FAILED DATA(read_failed).


    MODIFY ENTITIES OF zhims_i_bm_schserpac_hd IN LOCAL MODE
   ENTITY zhims_i_bm_schserpac_hd

 UPDATE
 FIELDS ( fromdt todt  ) WITH
   VALUE #(  FOR serpack  IN serpacks (
                 %key     = serpack-%key
                 %is_draft = serpack-%is_draft
                 schrtty = serpack-schrtty
                 serpack = serpack-serpack
                 fromdt = valid_from
                 todt   = valid_to

              %control = VALUE #(
                 serpack    = if_abap_behv=>mk-on
                 schrtty = if_abap_behv=>mk-on
                 fromdt    = if_abap_behv=>mk-on
                 todt      = if_abap_behv=>mk-on

                ) ) )
   MAPPED mapped_resp
   FAILED failed_resp
   REPORTED  reported_resp.

  ENDMETHOD.

ENDCLASS.

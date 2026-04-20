CLASS lhc_ZHIMS_I_BM_IPACK_HD DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_bm_ipack_hd RESULT result.

    METHODS set_valid_date FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_bm_ipack_hd~set_valid_date.

      METHODS earlynumbering_child1 FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_bm_ipack_hd\_child1.

       METHODS earlynumbering_child2 FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_bm_ipack_hd\_child2.

       METHODS earlynumbering_child3 FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_bm_ipack_hd\_child3.

      METHODS earlynumbering_child4 FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_bm_ipack_hd\_child4.

ENDCLASS.

CLASS lhc_ZHIMS_I_BM_IPACK_HD IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

      METHOD earlynumbering_child1.

 SELECT ipdpack AS ipack, itemno AS item_no FROM zipack_item1_dt
  FOR ALL ENTRIES IN @entities
  WHERE ipdpack = @entities-ipdpack
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE ipack = @ls_final_key-ipdpack
       INTO @DATA(lv_slno1).

      LOOP AT ls_final_key-%target INTO DATA(ls_item1).

        lv_slno1 += 1.
        ls_item1-itemno = lv_slno1.
        ls_item1-Ipdpack = ls_final_key-Ipdpack.
        APPEND VALUE #( %cid = ls_item1-%cid %is_draft = ls_item1-%is_draft %key = ls_item1-%key )
        TO mapped-zhims_i_bm_ipack_item1.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.


  METHOD earlynumbering_child2.

 SELECT ipdpack AS ipack, itemno AS item_no FROM zipack_item2_dt
  FOR ALL ENTRIES IN @entities
  WHERE ipdpack = @entities-ipdpack
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE ipack = @ls_final_key-ipdpack
       INTO @DATA(lv_slno2).

      LOOP AT ls_final_key-%target INTO DATA(ls_item2).

        lv_slno2 += 1.
        ls_item2-itemno = lv_slno2.
        ls_item2-Ipdpack = ls_final_key-Ipdpack.
        APPEND VALUE #( %cid = ls_item2-%cid %is_draft = ls_item2-%is_draft %key = ls_item2-%key )
        TO mapped-zhims_i_bm_ipack_item2.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

   METHOD earlynumbering_child3.

 SELECT ipdpack AS ipack, itemno AS item_no FROM zipack_item3_dt
  FOR ALL ENTRIES IN @entities
  WHERE ipdpack = @entities-ipdpack
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE ipack = @ls_final_key-ipdpack
       INTO @DATA(lv_slno3).

      LOOP AT ls_final_key-%target INTO DATA(ls_item3).

        lv_slno3 += 1.
        ls_item3-itemno = lv_slno3.
        ls_item3-Ipdpack = ls_final_key-Ipdpack.
        APPEND VALUE #( %cid = ls_item3-%cid %is_draft = ls_item3-%is_draft %key = ls_item3-%key )
        TO mapped-zhims_i_bm_ipack_item3.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_child4.

 SELECT ipdpack AS ipack, itemno AS item_no FROM zipack_item4_dt
  FOR ALL ENTRIES IN @entities
  WHERE ipdpack = @entities-ipdpack
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE ipack = @ls_final_key-ipdpack
       INTO @DATA(lv_slno4).

      LOOP AT ls_final_key-%target INTO DATA(ls_item4).

        lv_slno4 += 1.
        ls_item4-itemno = lv_slno4.
        ls_item4-Ipdpack = ls_final_key-Ipdpack.
        APPEND VALUE #( %cid = ls_item4-%cid %is_draft = ls_item4-%is_draft %key = ls_item4-%key )
        TO mapped-zhims_i_bm_ipack_item4.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD set_valid_date.

   DATA:  mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_bm_ipack_hd, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_bm_ipack_hd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_bm_ipack_hd.

   DATA(valid_from) = cl_abap_context_info=>get_system_date( ).

    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
                                               )->as( xco_cp_time=>format->abap
                                               )->value.
    READ ENTITIES OF zhims_i_bm_ipack_hd IN LOCAL MODE
 ENTITY zhims_i_bm_ipack_hd  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(ipdpacks)
 FAILED DATA(read_failed).


    MODIFY ENTITIES OF zhims_i_bm_ipack_hd IN LOCAL MODE
   ENTITY zhims_i_bm_ipack_hd

 UPDATE
 FIELDS ( vfrom vto  ) WITH
   VALUE #(  FOR ipdpack  IN ipdpacks (
                 %key     = ipdpack-%key
                 %is_draft = ipdpack-%is_draft
                 ipdpack = ipdpack-ipdpack
                 vfrom = valid_from
                 vto   = valid_to

              %control = VALUE #(
*                 ipdpack    = if_abap_behv=>mk-on
                 vfrom    = if_abap_behv=>mk-on
                 vto      = if_abap_behv=>mk-on

                ) ) )
   MAPPED mapped_resp
   FAILED failed_resp
   REPORTED  reported_resp.

  ENDMETHOD.

ENDCLASS.

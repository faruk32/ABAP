CLASS lhc_ZHIMS_I_BM_SERPABLOC_HD DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_bm_serpabloc_hd RESULT result.

      METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR create zhims_i_bm_serpabloc_hd\_child.

ENDCLASS.

CLASS lhc_ZHIMS_I_BM_SERPABLOC_HD IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

   method earlynumbering_child.

 SELECT serpack AS spack, itemno AS item_no FROM zbm_serpabli_dt
  FOR ALL ENTRIES IN @entities
  WHERE serpack = @entities-serpack
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE spack = @ls_final_key-serpack
       INTO @DATA(lv_slno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_slno += 1.
        ls_item-itemno = lv_slno.
        ls_item-Serpack = ls_final_key-Serpack.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key )
        TO mapped-zhims_i_bm_serpabloc_itm.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

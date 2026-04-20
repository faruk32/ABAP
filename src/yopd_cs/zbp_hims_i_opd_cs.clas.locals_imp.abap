CLASS lhc_ZHIMS_I_OPD_CS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_opd_cs RESULT result.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_cs.
    METHODS earlynumbering_create_item FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_cs\_child.

ENDCLASS.

CLASS lhc_ZHIMS_I_OPD_CS IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.

    SELECT SINGLE FROM zopd_cs FIELDS MAX( zdoctorid )  INTO @DATA(id_max).
    SELECT SINGLE FROM zopd_cs_dt FIELDS MAX( zdoctorid ) INTO @DATA(id_max1).

    LOOP AT entities INTO DATA(entity).
      IF id_max IS INITIAL.
        id_max = 1.
      ELSE.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.

      entity-zdoctorid = id_max.
      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key ) TO mapped-zhims_i_opd_cs.
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_create_item.

    SELECT zdoctorid AS doc_id, zslno AS slno FROM zopd_cs_itm_dt
    FOR ALL ENTRIES IN @entities
    WHERE zdoctorid = @entities-Zdoctorid
     INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE doc_id = @ls_final_key-Zdoctorid
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-Zslno = lv_itemno.
        ls_item-Zdoctorid = ls_final_key-Zdoctorid.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_opd_cs_itm.

      ENDLOOP.


    ENDLOOP.


  ENDMETHOD.

ENDCLASS.

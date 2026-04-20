CLASS LHC_ZHIMS_I_ZPHAR_HIDERFND DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.

    METHODS GET_INSTANCE_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
      IMPORTING KEYS REQUEST REQUESTED_AUTHORIZATIONS FOR ZHIMS_I_ZPHAR_HIDERFND RESULT RESULT.
    METHODS EARLYNUMBERING_CREATE FOR NUMBERING
      IMPORTING ENTITIES FOR CREATE ZHIMS_I_ZPHAR_HIDERFND.
      METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE ZHIMS_I_zphar_hiderfnd\_zphar_hiderfnd_I.

ENDCLASS.

CLASS LHC_ZHIMS_I_ZPHAR_HIDERFND IMPLEMENTATION.

  METHOD GET_INSTANCE_AUTHORIZATIONS.
  ENDMETHOD.

  METHOD earlynumbering_create.
  SELECT SINGLE FROM zphar_hiderfnd FIELDS MAX( zhide_refund_no )  INTO @DATA(id_max).
  SELECT SINGLE FROM zphar_hiderfnddt FIELDS MAX( zhiderefundno )  INTO @DATA(id_max1).


        LOOP AT entities INTO DATA(entity).

      IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      entity-ZhideRefundNo = id_max.

      APPEND CORRESPONDING #( entity ) TO mapped-ZHIMS_I_ZPHAR_HIDERFND.

    ENDLOOP.

  ENDMETHOD.

  METHOD EARLYNUMBERING_CBA_CHILD.
 SELECT zitemno as itemNo, zpatientid as patientid , zhiderefundno as hiderefundno  FROM zphar_hiderf_idt
  FOR ALL ENTRIES IN @entities
  WHERE zhiderefundno = @entities-ZhideRefundNo
  AND zpatientid = @entities-ZpatientId
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE hiderefundno = @ls_final_key-ZhideRefundNo
       AND patientid = @ls_final_key-ZpatientId
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-ZitemNo = lv_itemno.
        ls_item-ZhideRefundNo = ls_final_key-ZhideRefundNo.
        ls_item-ZpatientId = ls_final_key-ZpatientId.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-ZHIMS_I_ZPHAR_HIDERFND_I.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

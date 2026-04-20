CLASS lhc_zhims_i_zphar_rfndpay DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zphar_rfndpay RESULT result.
    METHODS earlynumbering_cba_phar_rfndpa FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_rfndpay\_phar_rfndpay_item.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_rfndpay.

ENDCLASS.

CLASS lhc_zhims_i_zphar_rfndpay IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zphar_rfndpay FIELDS MAX( zrfnd_pay_no )  INTO @DATA(id_max).
    LOOP AT entities INTO DATA(entity).
      id_max += 1.
      entity-ZrfndPayNo = id_max.
      APPEND VALUE #( %cid = entity-%cid  %key = entity-%key ) TO mapped-zhims_i_zphar_rfndpay.

    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_Phar_rfndpa.
    SELECT zrfnd_pay_no , item_no FROM zphar_rfndpay_it
  FOR ALL ENTRIES IN @entities
  WHERE zrfnd_pay_no = @entities-ZrfndPayNo
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( item_no ) FROM @lt_tab AS itemkeys
       WHERE zrfnd_pay_no = @ls_final_key-ZrfndPayNo
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-ItemNo = lv_itemno.
        ls_item-ZrfndPayNo = ls_final_key-ZrfndPayNo.
        APPEND VALUE #( %cid = ls_item-%cid  %key = ls_item-%key ) TO mapped-zhims_i_zphar_rfndpay_item.

      ENDLOOP.


    ENDLOOP.


  ENDMETHOD.

ENDCLASS.

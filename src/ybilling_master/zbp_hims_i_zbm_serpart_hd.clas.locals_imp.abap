*CLASS lhc_zhims_i_zbm_serpart_item DEFINITION INHERITING FROM cl_abap_behavior_handler.
*
*  PRIVATE SECTION.
*
*    METHODS set_valid_date FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR ZHIMS_I_ZBM_SERPART_ITEM~set_valid_date.
*
*ENDCLASS.
*
*CLASS lhc_zhims_i_zbm_serpart_item IMPLEMENTATION.
*
*  METHOD set_valid_date.
**
**  DATA:   mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_serpart_hd, "response parameters
**          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_serpart_hd,
**          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_serpart_hd.
**
**
**   DATA(valid_from) = cl_abap_context_info=>get_system_date( ).
**
**    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
**                                               )->as( xco_cp_time=>format->abap
**                                               )->value.
** READ ENTITIES OF zhims_i_zbm_serpart_hd IN LOCAL MODE
** ENTITY zhims_i_zbm_serpart_hd BY \_child
** FIELDS ( Validfo Validto )
** WITH CORRESPONDING #( keys )
** RESULT DATA(serpacks)
** FAILED DATA(read_failed).
**
**
***    MODIFY ENTITIES OF zhims_i_zbm_serpart_hd IN LOCAL MODE
***   ENTITY zhims_i_zbm_serpart_hd
**
** UPDATE
** FIELDS ( Validfo Validto  ) WITH
**   APPEND VALUE #(  FOR serpack  IN serpacks (
**                 %key     = serpack-%key
**                 %is_draft = serpack-%is_draft
**                 serpack = serpack-serpack
**                 Validfo = valid_from
**                 Validto   = valid_to
**
**              %control = VALUE #(
**                 Validfo    = if_abap_behv=>mk-on
**                 Validto      = if_abap_behv=>mk-on
**
**                ) ) )
**   MAPPED mapped_resp
**   FAILED failed_resp
**   REPORTED  reported_resp.
**
*  ENDMETHOD.
*
*ENDCLASS.

CLASS lhc_ZHIMS_I_ZBM_SERPART_HD DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zbm_serpart_hd RESULT result.

*    METHODS set_valid_date FOR DETERMINE ON SAVE
*      IMPORTING keys FOR zhims_i_zbm_serpart_hd~set_valid_date.

*    METHODS earlynumbering_create FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_zbm_serpart_hd.

      METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zbm_serpart_hd\_child .

ENDCLASS.

CLASS lhc_ZHIMS_I_ZBM_SERPART_HD IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.


*  METHOD earlynumbering_create.
*
**  SELECT SINGLE FROM zbm_serpart FIELDS MAX( serpack ) INTO @DATA(id_max).
**    LOOP AT entities INTO DATA(entity).
**      id_max += 1.
**      entity-serpack = id_max.
**
**      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_zbm_serpart_hd.
**    ENDLOOP.
*
*  ENDMETHOD.

    method earlynumbering_child.

 SELECT serpack AS spack, item AS itemno FROM zbm_serpart_i_dt
  FOR ALL ENTRIES IN @entities
  WHERE serpack = @entities-serpack
   INTO TABLE @DATA(lt_tab).


    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE spack = @ls_final_key-serpack
       INTO @DATA(lv_slno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_slno += 1.
        ls_item-item = lv_slno.
        ls_item-serpack = ls_final_key-serpack.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key )
        TO mapped-zhims_i_zbm_serpart_item.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

*  METHOD set_valid_date.
*
*  DATA:   mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zbm_serpart_item, "response parameters
*          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zbm_serpart_item,
*          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zbm_serpart_hd.
*
*
*   DATA(valid_from) = cl_abap_context_info=>get_system_date( ).
*
*    DATA(valid_to) = xco_cp=>sy->date( )->add( iv_day = 365
*                                               )->as( xco_cp_time=>format->abap
*                                               )->value.
*    READ ENTITIES OF zhims_i_zbm_serpart_hd IN LOCAL MODE
* ENTITY zhims_i_zbm_serpart_hd  ALL FIELDS
* WITH CORRESPONDING #( keys )
* RESULT DATA(serpacks)
* FAILED DATA(read_failed).
*
*
*    MODIFY ENTITIES OF zhims_i_zbm_serpart_item IN LOCAL MODE
*   ENTITY zhims_i_zbm_serpart_hd
*
* UPDATE
* FIELDS ( fromdt todt  ) WITH
*   VALUE #(  FOR serpack  IN serpacks (
*                 %key     = serpack-%key
*                 %is_draft = serpack-%is_draft
*                 schrtty = serpack-schrtty
*                 serpack = serpack-serpack
*                 fromdt = valid_from
*                 todt   = valid_to
*
*              %control = VALUE #(
*                 fromdt    = if_abap_behv=>mk-on
*                 todt      = if_abap_behv=>mk-on
*
*                ) ) )
*   MAPPED mapped_resp
*   FAILED failed_resp
*   REPORTED  reported_resp.
*
*  ENDMETHOD.

ENDCLASS.

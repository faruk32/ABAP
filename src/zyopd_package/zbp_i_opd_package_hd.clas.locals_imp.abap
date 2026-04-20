CLASS lhc_zi_opd_package_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_opd_package_hd RESULT result.
    METHODS plant_location FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_opd_package_hd~plant_location.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_opd_package_hd RESULT result.

    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zi_opd_package_hd~uploadexcel.
    METHODS earlynumbering_cba_item FOR NUMBERING
      IMPORTING entities FOR CREATE zi_opd_package_hd\_item.

ENDCLASS.

CLASS lhc_zi_opd_package_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_cba_item.
    SELECT material, itmno FROM zopd_pack_itdt
     FOR ALL ENTRIES IN @entities
     WHERE material = @entities-material

      INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( itmno ) FROM @lt_tab AS itemkeys
       WHERE material = @ls_final_key-material

       INTO @DATA(lv_itemno).
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-itmno = lv_itemno.
        ls_item-material = ls_final_key-material.

        DATA temp_cid TYPE string.
*          temp_cid = | { ls_item-%cid } | & | { lv_itemno } |.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zi_opd_package_it.
*        ENDDO.
      ENDLOOP.
********************************
    ENDLOOP.
  ENDMETHOD.

  METHOD plant_location.
    READ ENTITIES OF zi_opd_package_hd IN LOCAL MODE
      ENTITY zi_opd_package_hd
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_materials).
    DATA lv_matnr TYPE c LENGTH 18.
    DATA : report_error LIKE LINE OF reported-zi_opd_package_hd,
           failed_error LIKE LINE OF failed-zi_opd_package_hd.

    LOOP  AT lt_materials INTO DATA(ls_material).


      lv_matnr = ls_material-material.

      lv_matnr = |{ lv_matnr ALPHA = IN }|.
      SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @lv_matnr AND plantlocation = @ls_material-location INTO @DATA(l_location).
      IF sy-subrc = 0.

      ELSE.
*        APPEND VALUE #( %tky = ls_material-%tky
*                          %msg = new_message(
*                             id = 'ZPLANT'
*                             number = '003'
*                             severity = if_abap_behv_message=>severity-error
*                             v1 = ls_material-location ) ) TO reported-zi_opd_package_hd.

        DATA error_name TYPE sxco_ad_object_name.
        failed_error-%key = ls_material-%key.
        report_error-%element-%field-location = if_abap_behv=>mk-on.
        error_name =  'LOCATION'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |LOCATION| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
*                                                     text       = |{ ls_material-material ALPHA = OUT } Dose not Extend for This Location | ).
                                                     text       = | Material Dose not Extend for This Location | ).
        APPEND report_error  TO reported-zi_opd_package_hd.
        CLEAR: report_error.
        APPEND failed_error TO failed-zi_opd_package_hd.
        CLEAR: failed_error.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD uploadexcel.
    TYPES: BEGIN OF ty_pack_hdr,
             material    TYPE  matnr,
             location    TYPE  zlocation,
             materialdes TYPE  maktx,
             department  TYPE  ztypeofopd,
             docfee_appl TYPE  abap_boolean,
           END OF ty_pack_hdr,
           BEGIN OF ty_pack_item,
             material     TYPE  matnr,
             location     TYPE  zlocation,
*             itmno        TYPE zitm_no,
             component    TYPE c LENGTH 10,
             componentdes TYPE c LENGTH 100,
             unit_field   TYPE c LENGTH 2,
             qty          TYPE zquanty,
             nature       TYPE c LENGTH 25,
             remarks      TYPE c LENGTH 500,
             validfrom    TYPE zdate,
             validto      TYPE zdate,

*             availability TYPE abap_boolean,
           END OF ty_pack_item.
    DATA lv_matnr TYPE c LENGTH 18.
    DATA lt_pack_hdr_excel TYPE TABLE FOR CREATE zi_opd_package_hd.
    DATA lt_item_excel TYPE TABLE FOR CREATE zi_opd_package_hd\_item.

    DATA ls_pack_hdr_excel LIKE LINE OF lt_pack_hdr_excel.
    DATA ls_item_excel LIKE LINE OF lt_item_excel.

    DATA:  lt_pack_hdr TYPE TABLE OF ty_pack_hdr.
    DATA: lt_item TYPE TABLE OF ty_pack_item.

    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).

    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).
      DATA(lo_pack_hdr_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |PACKAGE| ).
      DATA(lo_item_ws) = lo_read_access->get_workbook( )->worksheet->for_name( |ITEM| ).


      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
      IF lo_pack_hdr_ws IS NOT INITIAL.

        lo_pack_hdr_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_pack_hdr ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.

      IF lo_item_ws IS NOT INITIAL.
        lo_item_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_item ) )->if_xco_xlsx_ra_operation~execute( ).
      ENDIF.
      IF lt_pack_hdr IS NOT INITIAL.
        LOOP AT lt_pack_hdr ASSIGNING FIELD-SYMBOL(<fs_pack>).

          lv_matnr = <fs_pack>-material.
          lv_matnr = |{ lv_matnr ALPHA = IN }|.
          ls_pack_hdr_excel-%cid = lv_matnr && <fs_pack>-location.
          ls_pack_hdr_excel-material    = lv_matnr   .
          ls_pack_hdr_excel-location    = <fs_pack>-location   .
          ls_pack_hdr_excel-materialdes = <fs_pack>-materialdes.
          ls_pack_hdr_excel-department  = <fs_pack>-department .
          ls_pack_hdr_excel-docfee_appl = <fs_pack>-docfee_appl.
          ls_pack_hdr_excel-zcreatedby  = username .
          ls_pack_hdr_excel-zcreatedat  = systime1.
*          " For item
          LOOP AT lt_item INTO DATA(ls_item) WHERE material = <fs_pack>-material AND location = <fs_pack>-location.


            ls_item_excel = VALUE #(
                                %cid_ref = ls_pack_hdr_excel-%cid
                                material = ls_pack_hdr_excel-material
                                location = ls_pack_hdr_excel-location
*                                 = ls_item-itmno
                                %target = VALUE #(
                                     (
                                       %cid = ls_pack_hdr_excel-material && ls_pack_hdr_excel-location && ls_item-component
                                       %key-material = ls_pack_hdr_excel-material
*                                       %key-itmno = ls_item-itmno
                                       %key-location = ls_pack_hdr_excel-location
                                       %key-component    =  ls_item-component
                                        componentdes =  ls_item-componentdes
                                        unitfield    =  ls_item-unit_field
                                        qty          =  ls_item-qty
                                        nature       =  ls_item-nature
                                        validfrom    =  ls_item-validfrom
                                        validto      =  ls_item-validto
                                        remarks      =  ls_item-remarks
                                       )
                                       ) ).
            APPEND ls_item_excel TO lt_item_excel.
            CLEAR : ls_item_excel.
          ENDLOOP.
          APPEND ls_pack_hdr_excel TO lt_pack_hdr_excel.
          CLEAR: ls_pack_hdr_excel.
        ENDLOOP.
        MODIFY ENTITIES OF zi_opd_package_hd IN LOCAL MODE
           ENTITY zi_opd_package_hd
           CREATE FIELDS ( material location materialdes department docfee_appl zcreatedby zcreatedat ) WITH lt_pack_hdr_excel
           CREATE BY \_item FIELDS
           ( material location component componentdes unitfield qty nature remarks validfrom validto  ) WITH lt_item_excel
           MAPPED DATA(lt_mapped_mu)
           FAILED DATA(lt_failed_mu)
           REPORTED DATA(lt_reported_mu).
      ENDIF.
    ENDIF.



  ENDMETHOD.

ENDCLASS.

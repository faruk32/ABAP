CLASS lhc_zhims_i_bm_serpals_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS mandatory_field_doctor FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_bm_serpals_item~mandatory_field_doctor.
    METHODS check_matnr_dtrange FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_bm_serpals_item~check_matnr_dtrange.

ENDCLASS.

CLASS lhc_zhims_i_bm_serpals_item IMPLEMENTATION.

  METHOD mandatory_field_doctor.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_bm_serpals_item.
    DATA reported_patient LIKE LINE OF reported-zhims_i_bm_serpals_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_bm_serpals IN LOCAL MODE
    ENTITY zhims_i_bm_serpals_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_bm_serpals_item
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_bm_serpals_item.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_bm_serpals_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD check_matnr_dtrange.
  READ ENTITIES OF zhims_i_bm_serpals IN LOCAL MODE
    ENTITY zhims_i_bm_serpals_item  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_matnr).

    DATA : report_error LIKE LINE OF reported-zhims_i_bm_serpals_item,
           failed_error LIKE LINE OF failed-zhims_i_bm_serpals_item.

    LOOP AT lt_matnr INTO DATA(ls_matnr).

      SELECT * FROM zbm_serp_alias_i
      WHERE payer = @ls_matnr-payer
      AND matnr = @ls_matnr-Matnr
      AND item <> @ls_matnr-Item
      INTO TABLE @DATA(lt_matnr_date).

      LOOP AT lt_matnr_date INTO DATA(ls_matnr_date).

        IF ( ls_matnr-validfo BETWEEN ls_matnr_date-validfo AND ls_matnr_date-validto OR
             ls_matnr-validto BETWEEN ls_matnr_date-validfo AND ls_matnr_date-validto OR
             ls_matnr_date-validfo BETWEEN ls_matnr-validfo AND ls_matnr-validto )
             AND ls_matnr-Matnr = ls_matnr_date-matnr.

          DATA error_name TYPE sxco_ad_object_name.
          failed_error-%key = ls_matnr-%key.
          report_error-%element-%field-Matnr = if_abap_behv=>mk-on.
          error_name =  'MATNR'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |MATNR| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = |{ ls_matnr-Matnr } Already exist in date range | ).
          APPEND report_error  TO reported-zhims_i_bm_serpals_item.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_bm_serpals_item.
          CLEAR: failed_error.

        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zhims_i_bm_serpals DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_bm_serpals IMPLEMENTATION.

  METHOD save_modified.

    """""""""""""""""""""""" Start of: LOG Generation | Billing Masters Service Package Alias """""""""""""""""""""""""

    " Internal Tables & Work Areas Declaration
    DATA: lt_zbm_serp_alias   TYPE STANDARD TABLE OF zbm_serp_alias,         "Table Name: ZBM_SERP_ALIAS
          ls_zbm_serp_alias   TYPE zbm_serp_alias,
          lt_alias_log        TYPE STANDARD TABLE OF zbmserpalias_log,       "Table Name: ZBMSERPALIAS_LOG
          ls_alias_log        TYPE zbmserpalias_log,                         "Table Name: ZBMSERPALIAS_LOG
          lt_zbm_serp_alias_i TYPE STANDARD TABLE OF zbm_serp_alias_i,       "Table Name: ZBM_SERP_ALIAS_I
          ls_zbm_serp_alias_i TYPE zbm_serp_alias_i,
          lt_alias_ilog       TYPE STANDARD TABLE OF zbmsrpaliasilog,        "Table Name: ZBMSERPALIASILG
          ls_alias_ilog       TYPE zbmsrpaliasilog.                          "Table Name: ZBMSERPALIASILG

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_SPALS',   "Number Range object for Service Pack Alias Log
          lv_interval          TYPE c LENGTH 2  VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4  VALUE 2025,
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.

    lo_get_number = cl_numberrange_buffer=>get_instance( ).

*---------------------- CREATE ------------------------
    IF create-zhims_i_bm_serpals IS NOT INITIAL.
      lt_zbm_serp_alias = CORRESPONDING #( create-zhims_i_bm_serpals
                                 MAPPING
*                                 CLIENT          = CLIENT
                                 payer           = payer
*                                 MATNR           = MATNR
                                 serpack         = serpack
                                 rate            = rate
                                 spalias         = spalias
                                 zlcllastchanged = zlcllastchanged
                                 zlastchanged    = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error).
      ENDTRY.

      LOOP AT lt_zbm_serp_alias INTO ls_zbm_serp_alias.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_alias_log.
        MOVE-CORRESPONDING ls_zbm_serp_alias TO ls_alias_log.
        ls_alias_log-logid              = lv_number.
        ls_alias_log-zchangedby         = sy-uname.
        ls_alias_log-zchangeat          = ztime.
        ls_alias_log-changing_operation = 'CREATE'.
        APPEND ls_alias_log TO lt_alias_log.
      ENDLOOP.

      IF lt_alias_log IS NOT INITIAL.
        INSERT zbmserpalias_log FROM TABLE @lt_alias_log.
      ENDIF.

      IF create-zhims_i_bm_serpals_item IS NOT INITIAL.
        lt_zbm_serp_alias_i = CORRESPONDING #( create-zhims_i_bm_serpals_item
                                      MAPPING
*                                      CLIENT          = CLIENT
                                      payer           = payer
                                      item            = item
                                      rate            = rate
                                      matnr           = matnr
                                      serpack         = serpack
                                      spalias         = spalias
                                      consumables     = consumables
                                      zlcllastchanged = zlcllastchanged
                                      zlastchanged    = zlastchanged ).

        LOOP AT lt_zbm_serp_alias_i INTO ls_zbm_serp_alias_i.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_alias_ilog.
          MOVE-CORRESPONDING ls_zbm_serp_alias_i TO ls_alias_ilog.
          ls_alias_ilog-logid              = lv_number.
          ls_alias_ilog-zchangedby         = sy-uname.
          ls_alias_ilog-zchangeat          = ztime.
          ls_alias_ilog-changing_operation = 'CREATE'.
          APPEND ls_alias_ilog TO lt_alias_ilog.
        ENDLOOP.

        IF lt_alias_ilog IS NOT INITIAL.
          INSERT zbmsrpaliasilog FROM TABLE @lt_alias_ilog.
        ENDIF.
      ENDIF.
    ENDIF.

*---------------------- UPDATE ------------------------
    IF update-zhims_i_bm_serpals IS NOT INITIAL.
      lt_zbm_serp_alias = CORRESPONDING #( update-zhims_i_bm_serpals
                                 MAPPING
*                                 CLIENT          = CLIENT
                                 payer           = payer
*                                 MATNR           = MATNR
                                 serpack         = serpack
                                 rate            = rate
                                 spalias         = spalias
                                 zlcllastchanged = zlcllastchanged
                                 zlastchanged    = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_update).
      ENDTRY.

      LOOP AT lt_zbm_serp_alias INTO ls_zbm_serp_alias.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_alias_log.
        MOVE-CORRESPONDING ls_zbm_serp_alias TO ls_alias_log.
        ls_alias_log-logid              = lv_number.
        ls_alias_log-zchangedby         = sy-uname.
        ls_alias_log-zchangeat          = ztime.
        ls_alias_log-changing_operation = 'UPDATE'.
        APPEND ls_alias_log TO lt_alias_log.
      ENDLOOP.

      IF lt_alias_log IS NOT INITIAL.
        INSERT zbmserpalias_log FROM TABLE @lt_alias_log.
      ENDIF.

      IF update-zhims_i_bm_serpals_item IS NOT INITIAL.
        lt_zbm_serp_alias_i = CORRESPONDING #( update-zhims_i_bm_serpals_item
                                      MAPPING
*                                      CLIENT          = CLIENT
                                      payer           = payer
                                      item            = item
                                      rate            = rate
                                      matnr           = matnr
                                      serpack         = serpack
                                      spalias         = spalias
                                      consumables     = consumables
                                      zlcllastchanged = zlcllastchanged
                                      zlastchanged    = zlastchanged ).

        LOOP AT lt_zbm_serp_alias_i INTO ls_zbm_serp_alias_i.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_alias_ilog.
          MOVE-CORRESPONDING ls_zbm_serp_alias_i TO ls_alias_ilog.
          ls_alias_ilog-logid              = lv_number.
          ls_alias_ilog-zchangedby         = sy-uname.
          ls_alias_ilog-zchangeat          = ztime.
          ls_alias_ilog-changing_operation = 'UPDATE'.
          APPEND ls_alias_ilog TO lt_alias_ilog.
        ENDLOOP.

        IF lt_alias_ilog IS NOT INITIAL.
          INSERT zbmsrpaliasilog FROM TABLE @lt_alias_ilog.
        ENDIF.
      ENDIF.
    ENDIF.

*---------------------- DELETE ------------------------
    IF delete-zhims_i_bm_serpals IS NOT INITIAL.
      lt_zbm_serp_alias = CORRESPONDING #( delete-zhims_i_bm_serpals
                                 MAPPING
*                                 CLIENT          = CLIENT
                                 payer           = payer
*                                 MATNR           = MATNR
*                                 SERPACK         = SERPACK
*                                 RATE            = RATE
*                                 SPALIAS         = SPALIAS
*                                 ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                 ZLASTCHANGED    = ZLASTCHANGED
                                  ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_del).
      ENDTRY.

      LOOP AT lt_zbm_serp_alias INTO ls_zbm_serp_alias.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_alias_log.
        MOVE-CORRESPONDING ls_zbm_serp_alias TO ls_alias_log.
        ls_alias_log-logid              = lv_number.
        ls_alias_log-zchangedby         = sy-uname.
        ls_alias_log-zchangeat          = ztime.
        ls_alias_log-changing_operation = 'DELETE'.
        APPEND ls_alias_log TO lt_alias_log.
      ENDLOOP.

      IF lt_alias_log IS NOT INITIAL.
        INSERT zbmserpalias_log FROM TABLE @lt_alias_log.
      ENDIF.

      IF delete-zhims_i_bm_serpals_item IS NOT INITIAL.
        lt_zbm_serp_alias_i = CORRESPONDING #( delete-zhims_i_bm_serpals_item
                                      MAPPING
*                                      CLIENT          = CLIENT
                                      payer           = payer
                                      item            = item
*                                      RATE            = RATE
*                                      MATNR           = MATNR
*                                      SERPACK         = SERPACK
*                                      SPALIAS         = SPALIAS
*                                      CONSUMABLES     = CONSUMABLES
*                                      ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                      ZLASTCHANGED    = ZLASTCHANGED
                                       ).

        LOOP AT lt_zbm_serp_alias_i INTO ls_zbm_serp_alias_i.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_alias_ilog.
          MOVE-CORRESPONDING ls_zbm_serp_alias_i TO ls_alias_ilog.
          ls_alias_ilog-logid              = lv_number.
          ls_alias_ilog-zchangedby         = sy-uname.
          ls_alias_ilog-zchangeat          = ztime.
          ls_alias_ilog-changing_operation = 'DELETE'.
          APPEND ls_alias_ilog TO lt_alias_ilog.
        ENDLOOP.

        IF lt_alias_ilog IS NOT INITIAL.
          INSERT zbmsrpaliasilog FROM TABLE @lt_alias_ilog.
        ENDIF.
      ENDIF.
    ENDIF.

    """""""""""""""""""""""" End of: LOG Generation | Billing Masters Service Package Alias """""""""""""""""""""""""


  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_bm_serpals DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_bm_serpals RESULT result.
    METHODS fileupload FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_bm_serpals~fileupload.
*    METHODS earlynumbering_cba_child FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_bm_serpals\_child.

    METHODS convert_date
      IMPORTING iv_date        TYPE zaadhar_no
      RETURNING VALUE(ev_date) TYPE zvdate.

ENDCLASS.

CLASS lhc_zhims_i_bm_serpals IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

*  METHOD earlynumbering_cba_Child.
*
*    SELECT payer AS payer, item AS itemno FROM zbmserpalias_idt
*    FOR ALL ENTRIES IN @entities
*    WHERE payer = @entities-Payer
*     INTO TABLE @DATA(lt_tab).
*
*
*
*    DATA(lt_final_keys) = entities.
*
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
*       WHERE payer = @ls_final_key-Payer
*       INTO @DATA(lv_slno).
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*
*        lv_slno += 1.
*        ls_item-item = lv_slno.
*        ls_item-Payer = ls_final_key-Payer.
*        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key )
*        TO mapped-zhims_i_bm_serpals_item.
*
*      ENDLOOP.
*
*
*    ENDLOOP.
*
*  ENDMETHOD.

  METHOD fileupload.
    TYPES: BEGIN OF ty_serpal,
             payer TYPE c LENGTH 100,
           END OF ty_serpal,
           BEGIN OF ty_serpalias,
             payer   TYPE c LENGTH 100,
             item    TYPE zitem_no,
             matnr   TYPE c LENGTH 18,
             rate    TYPE zrate,
             serpack TYPE c LENGTH 100,
             spalias TYPE c LENGTH 300,
             validfo  TYPE c LENGTH 12,
             validto  TYPE c LENGTH 12,
           END OF ty_serpalias.
    DATA: lt_excel_serpal TYPE TABLE OF ty_serpal.
    DATA: lt_excel_serpalias TYPE TABLE OF ty_serpalias.
    DATA lt_serpal_reg TYPE TABLE FOR CREATE zhims_i_bm_serpals.
    DATA ls_serpal_reg LIKE LINE OF lt_serpal_reg.
    DATA lt_serpalias_reg TYPE TABLE FOR CREATE zhims_i_bm_serpals\_child.
    DATA ls_serpalias_reg LIKE LINE OF lt_serpalias_reg.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).
      DATA(lo_serpal_sheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'B' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
      lo_serpal_sheet->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_excel_serpal ) )->if_xco_xlsx_ra_operation~execute( ).
      DATA(lo_serpalias_sheet) = lo_read_access->get_workbook( )->worksheet->at_position( 2 ).
      lo_selection_pattern =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'Z' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
*      lo_serpal_sheet->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_excel_serpal ) )->if_xco_xlsx_ra_operation~execute( ).
      lo_serpalias_sheet->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_excel_serpalias ) )->if_xco_xlsx_ra_operation~execute( ).
      LOOP AT lt_excel_serpal ASSIGNING FIELD-SYMBOL(<fs_serpal>).
        ls_serpal_reg-%cid = <fs_serpal>-payer.
*        ls_payer_hdr_excel-%is_draft = if_abap_behv=>mk-on.
        ls_serpal_reg-payer = to_upper( <fs_serpal>-payer ).
        LOOP AT lt_excel_serpalias ASSIGNING FIELD-SYMBOL(<fs_serpalias>)
        WHERE payer = <fs_serpal>-payer.
          DATA(lv_matnr) = |{ <fs_serpalias>-matnr ALPHA = IN }|.
          DATA(lv_payer) = to_upper( <fs_serpalias>-payer ).
          DATA(fromdate) = convert_date( <fs_serpalias>-validfo ).
          DATA(todate) = convert_date( <fs_serpalias>-validto ).
          ls_serpalias_reg = VALUE #(
                            %cid_ref = ls_serpal_reg-%cid
                            payer =  ls_serpal_reg-payer
*                                      uhid = ls_payer_hdr_excel-uhid
*                                      %is_draft = ls_payer_hdr_excel-%is_draft
                            %target = VALUE #(
                                 (
                                    %cid = ls_serpal_reg-payer && <fs_serpalias>-item
                                    %key-payer = lv_payer
                                    %key-item  = <fs_serpalias>-item
                                    matnr = lv_matnr
                                    rate = <fs_serpalias>-rate
                                    serpack = <fs_serpalias>-serpack
                                    spalias = <fs_serpalias>-spalias
                                    Validfo = fromdate
                                    Validto = todate
                                    ) ) ).
          APPEND ls_serpalias_reg TO lt_serpalias_reg.
          CLEAR: ls_serpalias_reg.
        ENDLOOP.
        APPEND ls_serpal_reg TO lt_serpal_reg.
        CLEAR: ls_serpal_reg.
      ENDLOOP.

      MODIFY ENTITIES OF zhims_i_bm_serpals IN LOCAL MODE
        ENTITY zhims_i_bm_serpals
        CREATE FIELDS ( payer ) WITH lt_serpal_reg
        CREATE BY \_child
          FIELDS
        ( payer item matnr  rate  serpack spalias Validfo Validto ) WITH lt_serpalias_reg
      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).
    ENDIF.
  ENDMETHOD.

  METHOD convert_date.
    IF strlen( iv_date ) = 10.
      DATA: new_date TYPE c LENGTH 8,
            day(2),
            month(2),
            year(4).

      day(2) = iv_date(2).
      month(2) = iv_date+3(2).
      year(4) = iv_date+6(4).
      new_date = |{ year }| &&  |{ month }| && |{ day }|.
      ev_date = CONV #( new_date ).
    ELSE.
      DATA(lv_message) =  |Formatting error in Excel Date(DD.MM.YYYY).|.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

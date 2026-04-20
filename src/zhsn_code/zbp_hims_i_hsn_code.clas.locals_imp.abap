CLASS lhc_zhims_i_hsn_code DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_hsn_code RESULT result.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_hsn_code~uploadexcel.
*    METHODS preview FOR MODIFY
*      IMPORTING keys FOR ACTION zhims_i_hsn_code~preview RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_hsn_code IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD uploadexcel.
    TYPES: BEGIN OF ty_hsn,
             matnr      TYPE c LENGTH 18,
             hsn        TYPE c LENGTH 16,
             cury_field TYPE c LENGTH 4,
             cgst       TYPE zamount,
             sgst       TYPE zamount,
             tax_code   TYPE c LENGTH 2,
           END OF ty_hsn.

    DATA lt_hsn_excel TYPE TABLE FOR CREATE zhims_i_hsn_code.

    DATA ls_hsn_excel LIKE LINE OF lt_hsn_excel.

    DATA: lt_hsn TYPE TABLE OF ty_hsn.



    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_lt_hsn_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'HSNCODE' ).

      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'AZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).
*      DATA(lo_selection_pattern2) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
*                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
*                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'Z' )
*                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
*                                    )->get_pattern(  ).
      lo_lt_hsn_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_hsn ) )->if_xco_xlsx_ra_operation~execute( ).

      LOOP AT lt_hsn ASSIGNING FIELD-SYMBOL(<fs_hsn>).
        ls_hsn_excel-%cid = <fs_hsn>-matnr && <fs_hsn>-hsn.
*        ss_payer_hdr_excel-%is_draft = if_abap_behv=>mk-on.
        DATA(lv_matnr) = |{ <fs_hsn>-matnr ALPHA = IN }|.
        ls_hsn_excel-matnr      = lv_matnr     .
        ls_hsn_excel-hsn        = <fs_hsn>-hsn       .
        ls_hsn_excel-cury_field = <fs_hsn>-cury_field.
        ls_hsn_excel-cgst       = <fs_hsn>-cgst      .
        ls_hsn_excel-sgst       = <fs_hsn>-sgst      .
        ls_hsn_excel-tax_code   = <fs_hsn>-tax_code  .
        APPEND ls_hsn_excel TO lt_hsn_excel.
        CLEAR: ls_hsn_excel.
      ENDLOOP.

      MODIFY ENTITIES OF zhims_i_hsn_code IN LOCAL MODE
      ENTITY zhims_i_hsn_code
      CREATE FIELDS ( matnr
                      hsn
                      cury_field
                      cgst
                      sgst
                      tax_code    ) WITH lt_hsn_excel

      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).


    ENDIF.
  ENDMETHOD.

*  METHOD preview.
*
*  ENDMETHOD.

ENDCLASS.

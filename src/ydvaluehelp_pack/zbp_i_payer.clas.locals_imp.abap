CLASS lhc_zi_payer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_payer RESULT result.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zi_payer~uploadexcel.
**********************************************************************
ENDCLASS.

CLASS lhc_zi_payer IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD uploadexcel.
    TYPES: BEGIN OF ty_officecode,
             payer   TYPE zpayer,
             offcode TYPE c LENGTH 50,
             plant   TYPE c LENGTH 20,
             area    TYPE c LENGTH 50,
             desig   TYPE c LENGTH 500,
             yadd    TYPE c LENGTH 500,
           END OF ty_officecode.

    DATA lt_officecode_excel TYPE TABLE FOR CREATE zi_payer.

    DATA ls_officecode_excel LIKE LINE OF lt_officecode_excel.

    DATA: lt_officecode TYPE TABLE OF ty_officecode.



    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_lt_officecode_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'OFFICECODE' ).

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
      lo_lt_officecode_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_officecode ) )->if_xco_xlsx_ra_operation~execute( ).

      LOOP AT lt_officecode ASSIGNING FIELD-SYMBOL(<fs_officecode>).
        ls_officecode_excel-%cid = <fs_officecode>-payer && <fs_officecode>-offcode.
*        ss_payer_hdr_excel-%is_draft = if_abap_behv=>mk-on.
        ls_officecode_excel-payer = <fs_officecode>-payer.
        ls_officecode_excel-offcode = <fs_officecode>-offcode.
        ls_officecode_excel-plant  =     <fs_officecode>-plant         .
        ls_officecode_excel-area   =     <fs_officecode>-area .
        ls_officecode_excel-desig    =     <fs_officecode>-desig  .
        ls_officecode_excel-yadd  =     <fs_officecode>-yadd.
        APPEND ls_officecode_excel TO lt_officecode_excel.
        CLEAR: ls_officecode_excel.
      ENDLOOP.

      MODIFY ENTITIES OF zi_payer IN LOCAL MODE
      ENTITY zi_payer
      CREATE FIELDS ( payer
                      offcode
                      plant
                      area
                      desig
                      yadd   ) WITH lt_officecode_excel

      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).


    ENDIF.
  ENDMETHOD.

ENDCLASS.

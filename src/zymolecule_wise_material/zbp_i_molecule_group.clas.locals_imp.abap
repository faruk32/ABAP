CLASS lhc_zi_molecule_group_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR ZI_MOLECULE_GROUP_ITEM RESULT result.

ENDCLASS.

CLASS lhc_zi_molecule_group_item IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zi_molecule_group DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

*    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
*      IMPORTING keys REQUEST requested_authorizations FOR zi_molecule_group RESULT result.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zi_molecule_group~uploadexcel.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_molecule_group RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zi_molecule_group RESULT result.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zi_molecule_group\_child.

ENDCLASS.

CLASS lhc_zi_molecule_group IMPLEMENTATION.

*  METHOD get_instance_authorizations.
*  ENDMETHOD.

  METHOD uploadexcel.
    TYPES: BEGIN OF ty_molecule,
             matnr         TYPE c LENGTH 18,
             maktx         TYPE maktx,
             sfmolecule    TYPE zsfmolecule,
             moleculename  TYPE zmolecule,
             moleculedes   TYPE zmoleculedes,
             productstatus TYPE zproductstatus,
             drugtype      TYPE zdrugtype,
             leadtime      TYPE zleadtime1,
             orderingcost  TYPE zorderingcost1,
             location      TYPE zloc_detl,

           END OF ty_molecule.

    DATA lt_molecule_excel TYPE TABLE FOR CREATE zi_molecule_group.

    DATA ls_molecule_excel LIKE LINE OF lt_molecule_excel.

    DATA: lt_molecule TYPE TABLE OF ty_molecule.



    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
*      DATA(lv_process) = <ls_keys>-%param-process.
      " LV_FILECONTENT must be populated  with the  complete file content of the .XLSX file
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Read Access for the worksheet at position 1 i.e the first  worksheet in the workbook.

*      DATA(lo_worksheet) = lo_read_access->get_workbook( )->worksheet->at_position( 1 ).
      DATA(lo_lt_molecule_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'MOLECULE' ).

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
      lo_lt_molecule_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_molecule ) )->if_xco_xlsx_ra_operation~execute( ).

      LOOP AT lt_molecule ASSIGNING FIELD-SYMBOL(<fs_molecule>).
        ls_molecule_excel-%cid = <fs_molecule>-matnr && <fs_molecule>-sfmolecule && <fs_molecule>-location.

        DATA(lv_matnr) = |{ <fs_molecule>-matnr ALPHA = IN }|.
        ls_molecule_excel-matnr          =     lv_matnr.
        ls_molecule_excel-sfmolecule     =     <fs_molecule>-sfmolecule.
        ls_molecule_excel-location       =     <fs_molecule>-location.
        ls_molecule_excel-maktx          =     <fs_molecule>-maktx.
        ls_molecule_excel-moleculename   =     <fs_molecule>-moleculename.
        ls_molecule_excel-moleculedes    =     <fs_molecule>-moleculedes  .
        ls_molecule_excel-productstatus  =     <fs_molecule>-productstatus.
        ls_molecule_excel-drugtype       =     <fs_molecule>-drugtype.
        ls_molecule_excel-leadtime       =     <fs_molecule>-leadtime.
        ls_molecule_excel-orderingcost   =     <fs_molecule>-orderingcost.

        APPEND ls_molecule_excel TO lt_molecule_excel.
        CLEAR: ls_molecule_excel.
      ENDLOOP.

      MODIFY ENTITIES OF zi_molecule_group IN LOCAL MODE
      ENTITY zi_molecule_group
      CREATE FIELDS ( matnr
                      sfmolecule
                      location
                      maktx
                      moleculename
                      moleculedes
                      productstatus
                      drugtype
                      leadtime
                      orderingcost
                       ) WITH lt_molecule_excel

      MAPPED DATA(lt_mapped_mu)
      FAILED DATA(lt_failed_mu)
      REPORTED DATA(lt_reported_mu).


    ENDIF.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD earlynumbering_cba_Child.
      SELECT Matnr, Sfmolecule, Location, slno FROM zmole_idt
    FOR ALL ENTRIES IN @entities
    WHERE matnr = @entities-Matnr
    AND Sfmolecule = @entities-Sfmolecule
    AND Location = @entities-Location
     INTO TABLE @DATA(lt_tab_draft).


    SELECT Matnr, Sfmolecule, Location, slno FROM zmole_i
  FOR ALL ENTRIES IN @entities
  WHERE matnr = @entities-Matnr
    AND Sfmolecule = @entities-Sfmolecule
    AND Location = @entities-Location
    INTO TABLE @DATA(lt_tab_db).

    DATA lv_itemno TYPE zmole_i-slno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      IF lt_tab_db IS NOT INITIAL.
        SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
         WHERE matnr = @ls_final_key-Matnr
           AND Sfmolecule = @ls_final_key-Sfmolecule
           and location = @ls_final_key-Location
         INTO @DATA(lv_itemno_db).
      ELSEIF lt_tab_draft IS NOT INITIAL.
        SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
           WHERE matnr = @ls_final_key-Matnr
           AND Sfmolecule = @ls_final_key-Sfmolecule
           and location = @ls_final_key-Location
           INTO @DATA(lv_itemno_draft).
      ENDIF.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).
        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          IF lv_itemno_draft IS NOT INITIAL AND lv_itemno_draft GT lv_itemno_db .
            lv_itemno = lv_itemno_draft + 1.
          ELSE.
            lv_itemno = lv_itemno_db + 1.
          ENDIF.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-slno = lv_itemno.
*        ls_item-opd_id = ls_final_key-opd_bill.
*        ls_item-payer = ls_final_key-payer.

*        DATA temp_cid TYPE string.

        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-ZI_MOLECULE_GROUP_ITEM.

      ENDLOOP.
********************************

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

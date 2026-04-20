CLASS lhc_zhims_i_doc_acco_ipd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_doc_acco_ipd RESULT result.
    METHODS setpredefined FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_doc_acco_ipd~setpredefined.
    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_doc_acco_ipd~uploadexcel.

ENDCLASS.

CLASS lhc_zhims_i_doc_acco_ipd IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD setpredefined.
    READ ENTITIES OF zhims_i_doc_acco_ipd IN LOCAL MODE
    ENTITY zhims_i_doc_acco_ipd ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_doc_ipd).
    LOOP AT it_doc_ipd INTO DATA(wa_doc_ipd).
      DATA doctorid TYPE lifnr.
      doctorid = |{ wa_doc_ipd-doctorid ALPHA = IN }|.
      SELECT SINGLE upper( doctorname ) FROM zvh_ext_hos_doc WHERE doctorid = @doctorid
      INTO @DATA(ls_doctorname).
      MODIFY ENTITIES OF zhims_i_doc_acco_ipd IN LOCAL MODE
      ENTITY zhims_i_doc_acco_ipd UPDATE FIELDS ( docname )
      WITH VALUE #( ( %key = wa_doc_ipd-%key
                      %is_draft = wa_doc_ipd-%is_draft
                      docname = ls_doctorname
                      %control-docname = if_abap_behv=>mk-on    ) ).
      CLEAR : doctorid.
    ENDLOOP.


  ENDMETHOD.

  METHOD uploadexcel.
    " 1. Data Definitions tailored for IPD Entity
    " Ensure 'zhims_i_doc_acco_ipd' matches your actual Interface View / Behavior Definition name
    DATA: lt_create_data TYPE TABLE FOR CREATE zhims_i_doc_acco_ipd,
          ls_create_data LIKE LINE OF lt_create_data.

    " 2. Local Structure to hold Excel cell values (Must match Excel Column Order)
    TYPES: BEGIN OF ty_ipd,
             doctorid         TYPE zdoctoruid,
             docname          TYPE zdoctorname,
             payercat         TYPE zpayer_cat,
             payerid          TYPE zadm_id,
             payer            TYPE zpackage_details,
             role             TYPE zrplay,
             typecase         TYPE zadm_status,
             general_per      TYPE zdocpercentage,
             cardiology       TYPE zdocpercentage,
             hematologist     TYPE zdocpercentage,
             padeatrict       TYPE zdocpercentage,
             radiation        TYPE zdocpercentage,
             brachy           TYPE zdocpercentage,
             chemo            TYPE zamount,
             radiation_fix    TYPE zamount,
             kidneybio        TYPE zamount,
             retuximab        TYPE zamount,
             open_ot          TYPE zdocpercentage,
             nephrouro        TYPE zamount,
             cag              TYPE zdocpercentage,
             cbg              TYPE zdocpercentage,
             ptca_ss          TYPE zamount,
             ptca_ds          TYPE zamount,
             ptca_ts          TYPE zamount,
             ppm_dddr         TYPE zamount,
             dc_mri_icd       TYPE zamount,
             crt_p_mri        TYPE zamount,
             crt_d_mri        TYPE zamount,
             reference        TYPE zdocpercentage,
             referal_fix_rate TYPE zamount,
             pshysiotherapy   TYPE zamount,
             all_pack         TYPE zdocpercentage,
             puv_fulguration  TYPE zamount,
             pyeloplastyopen  TYPE zamount,
             pyeloplastylap   TYPE zamount,
             pd_cath_inj      TYPE zamount,
             phimisis_gr_a    TYPE zamount,
             hernia_gr_b      TYPE zamount,
             hernia_gr_c      TYPE zamount,
             udt_uni_open     TYPE zamount,
             udt_bil_open     TYPE zamount,
             overidop_gr_d    TYPE zamount,
             appendix_gr_c    TYPE zamount,
             cholecyst_gr_c   TYPE zamount,
           END OF ty_ipd.

    DATA: lt_ipd_str TYPE TABLE OF ty_ipd.

    " 3. Read File Content
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_filecontent) = <ls_keys>-%param-filecontent.
      DATA(lo_read_access) = xco_cp_xlsx=>document->for_file_content( lv_filecontent )->read_access( ).

      " Assuming the Worksheet name is 'IPD'
      DATA(lo_lt_ipd_str_ws) = lo_read_access->get_workbook( )->worksheet->for_name( 'IPD' ).

      " Adjusted column range to accommodate the larger number of fields in IPD table
      DATA(lo_selection_pattern) =  xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                                    )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                                    )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'BZ' )
                                    )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                                    )->get_pattern(  ).

      lo_lt_ipd_str_ws->select( lo_selection_pattern )->row_stream( )->operation->write_to( REF #( lt_ipd_str ) )->if_xco_xlsx_ra_operation~execute( ).
      DELETE ADJACENT DUPLICATES FROM lt_ipd_str.

      " 4. Loop and Map Data
      LOOP AT lt_ipd_str ASSIGNING FIELD-SYMBOL(<fs_ipd_str>).
        " Get System Info
        TRY.
            DATA(userid)   = cl_abap_context_info=>get_user_business_partner_id( ).
          CATCH cx_abap_context_info_error.
        ENDTRY.
        TRY.
            DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).

        " Generate UUID
        TRY.
            DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
        ENDTRY.

        " Map Fields to EML Structure
        ls_create_data = VALUE #(
            %cid             = lv_uuid && <fs_ipd_str>-doctorid && <fs_ipd_str>-payercat && <fs_ipd_str>-payerid
            %key-zuid        = lv_uuid
            %key-doctorid    = <fs_ipd_str>-doctorid
            %key-payercat    = <fs_ipd_str>-payercat
            %key-payerid     = <fs_ipd_str>-payerid
            docname          = to_upper( <fs_ipd_str>-docname )
            payer            = to_upper( <fs_ipd_str>-payer )
            role             = to_upper( <fs_ipd_str>-role )
            typecase         = to_upper( <fs_ipd_str>-typecase )
            cukyfield       = 'INR'

            " --- Percentages ---
            generalper      = <fs_ipd_str>-general_per
            cardiology       = <fs_ipd_str>-cardiology
            hematologist     = <fs_ipd_str>-hematologist
            padeatrict       = <fs_ipd_str>-padeatrict
            radiation        = <fs_ipd_str>-radiation
            brachy           = <fs_ipd_str>-brachy
            open_ot          = <fs_ipd_str>-open_ot
            cag              = <fs_ipd_str>-cag
            cbg              = <fs_ipd_str>-cbg
            reference        = <fs_ipd_str>-reference
            all_pack         = <fs_ipd_str>-all_pack

            " --- Amounts ---
            chemo            = <fs_ipd_str>-chemo
            radiation_fix    = <fs_ipd_str>-radiation_fix
            kidneybio        = <fs_ipd_str>-kidneybio
            retuximab        = <fs_ipd_str>-retuximab
            nephrouro        = <fs_ipd_str>-nephrouro
            ptcass          = <fs_ipd_str>-ptca_ss
            ptcads          = <fs_ipd_str>-ptca_ds
            ptcats          = <fs_ipd_str>-ptca_ts
            ppmdddr         = <fs_ipd_str>-ppm_dddr
            dcmriicd       = <fs_ipd_str>-dc_mri_icd
            crtpmri        = <fs_ipd_str>-crt_p_mri
            crtdmri        = <fs_ipd_str>-crt_d_mri
            referalfixrate = <fs_ipd_str>-referal_fix_rate
            pshysiotherapy   = <fs_ipd_str>-pshysiotherapy
            puv_fulguration  = <fs_ipd_str>-puv_fulguration
            pyeloplastyopen  = <fs_ipd_str>-pyeloplastyopen
            pyeloplastylap   = <fs_ipd_str>-pyeloplastylap
            pd_cath_inj      = <fs_ipd_str>-pd_cath_inj
            phimisis_gr_a    = <fs_ipd_str>-phimisis_gr_a
            hernia_gr_b      = <fs_ipd_str>-hernia_gr_b
            hernia_gr_c      = <fs_ipd_str>-hernia_gr_c
            udt_uni_open     = <fs_ipd_str>-udt_uni_open
            udt_bil_open     = <fs_ipd_str>-udt_bil_open
            overidop_gr_d    = <fs_ipd_str>-overidop_gr_d
            appendix_gr_c    = <fs_ipd_str>-appendix_gr_c
            cholecyst_gr_c   = <fs_ipd_str>-cholecyst_gr_c

            " --- Audit Fields ---
            zcreatedby        = userid
            zcreatedat        = systime
            zchangedby        = userid
            zlcllastchanged   = systime
            zlastchanged      = systime
            ).

        APPEND ls_create_data TO lt_create_data.
        CLEAR : ls_create_data, lv_uuid, time_zone, systime_local, systime_date, userid.
      ENDLOOP.

      " 5. Modify Entity (Save to DB via EML)
      IF lt_create_data IS NOT INITIAL.
        MODIFY ENTITIES OF zhims_i_doc_acco_ipd IN LOCAL MODE
          ENTITY zhims_i_doc_acco_ipd
          CREATE FIELDS ( zuid doctorid payercat payerid payer docname
                          role typecase cukyfield
                          generalper cardiology hematologist padeatrict
                          radiation brachy open_ot cag cbg reference all_pack
                          chemo radiation_fix kidneybio retuximab nephrouro
                          ptcass ptcads ptcats ppmdddr dcmriicd
                          crtpmri crtdmri referalfixrate pshysiotherapy
                          puv_fulguration pyeloplastyopen pyeloplastylap pd_cath_inj
                          phimisis_gr_a hernia_gr_b hernia_gr_c udt_uni_open
                          udt_bil_open overidop_gr_d appendix_gr_c cholecyst_gr_c
                          zcreatedby zcreatedat zchangedby
                          zlcllastchanged zlastchanged ) WITH lt_create_data
          MAPPED DATA(ls_mapped)
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported).
      ENDIF.

      " 6. Reporting Messages
      IF ls_failed IS INITIAL.
        APPEND VALUE #( %key = ls_create_data-%key
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                      text = 'IPD Excel Data Uploaded Successfully' )
                      ) TO reported-zhims_i_doc_acco_ipd.
      ELSE.
        LOOP AT ls_reported-zhims_i_doc_acco_ipd INTO DATA(ls_rep).
          APPEND ls_rep TO reported-zhims_i_doc_acco_ipd.
          APPEND VALUE #( %tky = ls_rep-%tky
                          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                  text = |{ ls_rep-%cid } Error parsing Excel file.| )
                  ) TO reported-zhims_i_doc_acco_ipd.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

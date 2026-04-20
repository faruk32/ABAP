*CLASS lhc_zhims_i_zopd_oncology_medc DEFINITION INHERITING FROM cl_abap_behavior_handler.
*
*  PRIVATE SECTION.
*
*    METHODS mandatory_field_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_zopd_oncology_medc~mandatory_field_check.
*
*ENDCLASS.

*CLASS lhc_zhims_i_zopd_oncology_medc IMPLEMENTATION.

*  METHOD mandatory_field_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zopd_oncology_medc.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_zopd_oncology_medc.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
*    ENTITY zhims_i_zopd_oncology_medc
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zopd_oncology_medc
*                FROM VALUE #( ( %key = entity-%key  ) )
*                REQUEST permission_request
*                RESULT DATA(permission_result)
*                FAILED DATA(failed_permission_result)
*                REPORTED DATA(reported_permission_result).
*
*      LOOP AT components_permission_request INTO component_permission_request.
*
*        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
*        "So we have to retrieve the information for the current entity
*        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure
*
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid slno = entity-slno   ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zopd_oncology_medc.
*
*          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
*          "add the value via assigning value to the field of a structure
*
*          CLEAR reported_patient.
*          reported_patient-%tky = entity-%tky.
*          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
*          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
*          DATA(error_lable) = CONV string( '' ).
*          TRY.
*              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_lable = error_name.
*          ENDTRY.
*          reported_patient-%msg = new_message_with_text(
*                                                           severity = if_abap_behv_message=>severity-error
*                                                           text       = |Mandatory field { error_lable } is Empty| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient  TO reported-zhims_i_zopd_oncology_medc.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.

*ENDCLASS.

CLASS lhc_zhims_i_zopd_oncology DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

*    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
*      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zopd_oncology RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zopd_oncology RESULT result.
    METHODS fetchopd_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_oncology~fetchopd_data.
    METHODS sys_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zopd_oncology~sys_datetime.
    METHODS oncology_print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zopd_oncology~oncology_print.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zopd_oncology RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zopd_oncology RESULT result.
    METHODS fetchpreviousdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zopd_oncology~fetchpreviousdata.
*    METHODS mandatory_field_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_zopd_oncology~mandatory_field_check.

    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zopd_oncology\_med.

    DATA:
mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhims_i_zopd_oncology IMPLEMENTATION.

*  METHOD get_instance_authorizations.
*  ENDMETHOD.

*  METHOD get_global_authorizations.
*  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ONCOLOGY'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
      ENTITY zhims_i_zopd_oncology
      ALL  FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_oncology).

*      LOOP AT lt_oncology ASSIGNING FIELD-SYMBOL(<fs_oncology>).
*
*  " Temporary variables for dynamic fields
*  DATA(lv_painscore)   = <fs_oncology>-painscore.
*  DATA(lv_painmanage)  = <fs_oncology>-painmanage.
*  DATA(lv_hosest)      = <fs_oncology>-hosest.
*  DATA(lv_neckab)      = <fs_oncology>-neckab.
*
*  " Clear values when main condition is NO
*  IF <fs_oncology>-painscrn = 'NO'.
*    CLEAR: lv_painscore, lv_painmanage.
*  ENDIF.
*
*  IF <fs_oncology>-hosreq = 'NO'.
*    CLEAR: lv_hosest.
*  ENDIF.
*
*  IF <fs_oncology>-necktend = 'NO' AND <fs_oncology>-Neckthyro = 'NO'.
*    CLEAR: lv_neckab.
*  ENDIF.
*
*  APPEND VALUE #(
*    %tky = <fs_oncology>-%tky
*
*    " PAINSCORE section
*    %control-painscore = COND #(
*      WHEN <fs_oncology>-painscrn = 'YES' THEN if_abap_behv=>fc-c-visible
*      ELSE if_abap_behv=>fc-c-invisible )
*
*    %field-painscore = COND #(
*      WHEN <fs_oncology>-painscrn = 'YES' THEN if_abap_behv=>fc-f-mandatory
*      ELSE if_abap_behv=>fc-f-read_only )
*
*    painscore = lv_painscore
*
*    " PAINMANAGE section
*    %control-painmanage = COND #(
*      WHEN <fs_oncology>-painscrn = 'YES' THEN if_abap_behv=>fc-c-visible
*      ELSE if_abap_behv=>fc-c-invisible )
*
*    %field-painmanage = COND #(
*      WHEN <fs_oncology>-painscrn = 'YES' THEN if_abap_behv=>fc-f-mandatory
*      ELSE if_abap_behv=>fc-f-read_only )
*
*    painmanage = lv_painmanage
*
*    " HOSEST section
*    %control-hosest = COND #(
*      WHEN <fs_oncology>-hosreq = 'YES' THEN if_abap_behv=>fc-c-visible
*      ELSE if_abap_behv=>fc-c-invisible )
*
*    %field-hosest = COND #(
*      WHEN <fs_oncology>-hosreq = 'YES' THEN if_abap_behv=>fc-f-mandatory
*      ELSE if_abap_behv=>fc-f-read_only )
*
*    hosest = lv_hosest
*
*    " NECKAB section (based on OR condition)
*    %control-neckab = COND #(
*      WHEN <fs_oncology>-necktender = 'YES' OR <fs_oncology>-neckthyrom = 'YES'
*      THEN if_abap_behv=>fc-c-visible
*      ELSE if_abap_behv=>fc-c-invisible )
*
*    %field-neckab = COND #(
*      WHEN <fs_oncology>-necktender = 'YES' OR <fs_oncology>-neckthyrom = 'YES'
*      THEN if_abap_behv=>fc-f-mandatory
*      ELSE if_abap_behv=>fc-f-read_only )
*
*    neckab = lv_neckab
*
*    " Standard actions
*    %action-oncology_print = COND #(
*      WHEN <fs_oncology>-%is_draft = if_abap_behv=>mk-off OR ls_auth-readflag IS NOT INITIAL
*      THEN if_abap_behv=>fc-o-enabled
*      ELSE if_abap_behv=>fc-o-disabled )
*
*    %action-edit = COND #(
*      WHEN ls_auth-updateflag IS NOT INITIAL
*      THEN if_abap_behv=>fc-o-enabled
*      ELSE if_abap_behv=>fc-o-disabled )
*
*    %update = COND #(
*      WHEN ls_auth-updateflag IS NOT INITIAL
*      THEN if_abap_behv=>fc-o-enabled
*      ELSE if_abap_behv=>fc-o-disabled )
*
*    %delete = COND #(
*      WHEN ls_auth-deleteflag IS NOT INITIAL
*      THEN if_abap_behv=>fc-o-enabled
*      ELSE if_abap_behv=>fc-o-disabled )
*
*  ) TO result.
*
*ENDLOOP.


    LOOP AT lt_oncology ASSIGNING FIELD-SYMBOL(<fs_oncology>).
      APPEND VALUE #( %tky = <fs_oncology>-%tky

****Comment by Avik Sur
*       %field-painscore = COND #( WHEN <fs_oncology>-painscrn = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
*       %field-painmanage = COND #( WHEN <fs_oncology>-painscrn = 'YES'
*                                   THEN if_abap_behv=>fc-f-mandatory
*                                   ELSE if_abap_behv=>fc-f-read_only )
****Comment by Avik Sur
*       %field-Neckab = COND #( WHEN <fs_urology>-Necktender = 'YES' OR <fs_urology>-Neckthryom = 'YES'
*                               THEN if_abap_behv=>fc-f-mandatory
*                               ELSE if_abap_behv=>fc-f-read_only )

        %field-hosest = COND #( WHEN <fs_oncology>-hosreq = 'YES'
                                   THEN if_abap_behv=>fc-f-mandatory
                                   ELSE if_abap_behv=>fc-f-read_only )

        %action-oncology_print  = COND #( WHEN <fs_oncology>-%is_draft = if_abap_behv=>mk-off AND ls_auth-readflag IS NOT INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )

          %action-edit  = COND #( WHEN ls_auth-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

        %update = COND #(  WHEN ls_auth-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

       %delete = COND #(  WHEN ls_auth-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
                                   ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD fetchopd_data.

    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
      ENTITY zhims_i_zopd_oncology ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).

    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).
      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.
      MODIFY ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
      ENTITY zhims_i_zopd_oncology
      UPDATE FIELDS ( patientname gender patientid opddate doctorname doctorid age ageunit
                      payername phybp phytemp phyres phypulse phyreh
                      painscore painscrn phynote )
      WITH VALUE #( ( %key        = wa_nurse-%key
                      %is_draft   = wa_nurse-%is_draft
                      patientname = ls_pat_detl-patientname
                      gender      = ls_pat_detl-gender
                      patientid   = ls_pat_detl-patientid
                      opddate     = ls_pat_detl-opddate
                      doctorname  = ls_pat_detl-doctorname
                      doctorid    = ls_pat_detl-doctorid
                      age         = ls_pat_detl-age
                      ageunit     = ls_pat_detl-age_unit
                      payername   = ls_pat_detl-payername
                      phybp       =  ls_nur_detl-bodypres
                      phytemp     =  ls_nur_detl-bodytemp
                      phyres      =  ls_nur_detl-resprate
                      phypulse    =  ls_nur_detl-pulse
                      phyreh      =  ls_nur_detl-resprate
                      painscore   =  ls_nur_detl-painscore
                      painscrn    =  pain_screen
                      phynote     = ls_nur_detl-emrnote
                  %control  = VALUE #(
                      patientname = if_abap_behv=>mk-on
                      gender      = if_abap_behv=>mk-on
                      patientid   = if_abap_behv=>mk-on
                      opddate     = if_abap_behv=>mk-on
                      doctorname  = if_abap_behv=>mk-on
                      doctorid    = if_abap_behv=>mk-on
                      age         = if_abap_behv=>mk-on
                      ageunit     = if_abap_behv=>mk-on
                      payername   = if_abap_behv=>mk-on
                      phybp       = if_abap_behv=>mk-on
                      phytemp     = if_abap_behv=>mk-on
                      phyres      = if_abap_behv=>mk-on
                      phypulse    = if_abap_behv=>mk-on
                      phyreh      = if_abap_behv=>mk-on
                      painscore   = if_abap_behv=>mk-on
                      painscrn    = if_abap_behv=>mk-on
                      phynote     = if_abap_behv=>mk-on

                       ) ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD sys_datetime.
    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
      ENTITY zhims_i_zopd_oncology ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_oncology).

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    MODIFY ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
      ENTITY zhims_i_zopd_oncology
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_oncology IN it_oncology (
                                                %key = ls_oncology-%key
                                                %is_draft = ls_oncology-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
  ENDMETHOD.

  METHOD oncology_print.

*    TYPES: BEGIN OF TY_ROW1_FIELD,
*             CORY  TYPE ZURO_CHECK,
*             COGY  TYPE ZURO_CHECK,
*             COOBY TYPE ZURO_CHECK,
*             COEY  TYPE ZURO_CHECK,
*             COCY  TYPE ZURO_CHECK,
*             CODY  TYPE ZURO_CHECK,
*             CORN  TYPE ZURO_CHECK,
*             COGN  TYPE ZURO_CHECK,
*             COOBN TYPE ZURO_CHECK,
*             COEN  TYPE ZURO_CHECK,
*             COCN  TYPE ZURO_CHECK,
*             CODN  TYPE ZURO_CHECK,
*             COABF TYPE ZCHAR1000,
*             EOTH  TYPE ZCHAR1000,
*             EPIY  TYPE ZURO_CHECK,
*             EPTY  TYPE ZURO_CHECK,
*             EJAY  TYPE ZURO_CHECK,
*             EPEY  TYPE ZURO_CHECK,
*             EPIN  TYPE ZURO_CHECK,
*             EPTN  TYPE ZURO_CHECK,
*             EJAN  TYPE ZURO_CHECK,
*             EPEN  TYPE ZURO_CHECK,
*             EYABF TYPE ZCHAR1000,
*           END OF TY_ROW1_FIELD.
*
*    TYPES: BEGIN OF TY_ROW2_FIELD,
*             THLIY TYPE ZURO_CHECK,
*             THORY TYPE ZURO_CHECK,
*             THSAY TYPE ZURO_CHECK,
*             THPHY TYPE ZURO_CHECK,
*             THBLY TYPE ZURO_CHECK,
*             THSWY TYPE ZURO_CHECK,
*             THLIN TYPE ZURO_CHECK,
*             THORN TYPE ZURO_CHECK,
*             THSAN TYPE ZURO_CHECK,
*             THPHN TYPE ZURO_CHECK,
*             THBLN TYPE ZURO_CHECK,
*             THSWN TYPE ZURO_CHECK,
*             THABF TYPE ZCHAR1000,
*             REEFY TYPE ZURO_CHECK,
*             REASY TYPE ZURO_CHECK,
*             REPEY TYPE ZURO_CHECK,
*             RECHY TYPE ZURO_CHECK,
*             GGENY TYPE ZURO_CHECK,
*             GEPRY TYPE ZURO_CHECK,
*             REEFN TYPE ZURO_CHECK,
*             REASN TYPE ZURO_CHECK,
*             REPEN TYPE ZURO_CHECK,
*             RECHN TYPE ZURO_CHECK,
*             GGENN TYPE ZURO_CHECK,
*             GEPRN TYPE ZURO_CHECK,
*             REABF TYPE ZCHAR1000,
*             GEABF TYPE ZCHAR1000,
*           END OF TY_ROW2_FIELD.
*
*    TYPES: BEGIN OF TY_ROW3_FIELD,
*             NTEY   TYPE ZURO_CHECK,
*             NMAY   TYPE ZURO_CHECK,
*             NTRY   TYPE ZURO_CHECK,
*             NTHY   TYPE ZURO_CHECK,
*             NNOY   TYPE ZURO_CHECK,
*             NNESY  TYPE ZURO_CHECK,
*             NMOY   TYPE ZURO_CHECK,
*             NBRY   TYPE ZURO_CHECK,
*             PORY   TYPE ZURO_CHECK,
*             PAPY   TYPE ZURO_CHECK,
*             PINY   TYPE ZURO_CHECK,
*             NTEN   TYPE ZURO_CHECK,
*             NMAN   TYPE ZURO_CHECK,
*             NTRN   TYPE ZURO_CHECK,
*             NTHN   TYPE ZURO_CHECK,
*             NNON   TYPE ZURO_CHECK,
*             NNESN  TYPE ZURO_CHECK,
*             NMON   TYPE ZURO_CHECK,
*             NBRN   TYPE ZURO_CHECK,
*             PORN   TYPE ZURO_CHECK,
*             PAPN   TYPE ZURO_CHECK,
*             PINN   TYPE ZURO_CHECK,
*             NABF   TYPE ZCHAR1000,
*             PABF   TYPE ZCHAR1000,         "ZNEW_ABNOMAL,
*             CAPEY  TYPE ZURO_CHECK,
*             CACAY  TYPE ZURO_CHECK,
*             CAPARY TYPE ZURO_CHECK,
*             MABY   TYPE ZURO_CHECK,
*             MDIY   TYPE ZURO_CHECK,
*             MWAY   TYPE ZURO_CHECK,
*             MDEY   TYPE ZURO_CHECK,
*             MLIY   TYPE ZURO_CHECK,
*             NUCOY  TYPE ZURO_CHECK,
*             NUABY  TYPE ZURO_CHECK,
*             CAPEN  TYPE ZURO_CHECK,
*             CACAN  TYPE ZURO_CHECK,
*             CAPARN TYPE ZURO_CHECK,
*             MABN   TYPE ZURO_CHECK,
*             MDIN   TYPE ZURO_CHECK,
*             MWAN   TYPE ZURO_CHECK,
*             MDEN   TYPE ZURO_CHECK,
*             MLIN   TYPE ZURO_CHECK,
*             NUCON  TYPE ZURO_CHECK,
*             NUABN  TYPE ZURO_CHECK,
*             CAABF  TYPE ZCHAR1000,
*             MABF   TYPE ZCHAR1000,
*             NUABF  TYPE ZCHAR1000,
*           END OF TY_ROW3_FIELD.
*
*    TYPES: BEGIN OF TY_ROW4_FIELD,
*             LYOTH  TYPE ZCHAR1000,
*             ADIY   TYPE ZURO_CHECK,
*             ASOY   TYPE ZURO_CHECK,
*             AMAY   TYPE ZURO_CHECK,
*             ATEY   TYPE ZURO_CHECK,
*             ABOY   TYPE ZURO_CHECK,
*             AORY   TYPE ZURO_CHECK,
*             AHEY   TYPE ZURO_CHECK,
*             APRY   TYPE ZURO_CHECK,
*             AHAY   TYPE ZURO_CHECK,
*             ASPY   TYPE ZURO_CHECK,
*             AFISSY TYPE ZURO_CHECK,
*             AFISTY TYPE ZURO_CHECK,
*             AGRY   TYPE ZURO_CHECK,
*             ATNEY  TYPE ZURO_CHECK,
*             ABLY   TYPE ZURO_CHECK,
*             AMUY   TYPE ZURO_CHECK,
*             LNEY   TYPE ZURO_CHECK,
*             LXIY   TYPE ZURO_CHECK,
*             LGRY   TYPE ZURO_CHECK,
*             ADIN   TYPE ZURO_CHECK,
*             ASON   TYPE ZURO_CHECK,
*             AMAN   TYPE ZURO_CHECK,
*             ATEN   TYPE ZURO_CHECK,
*             ABON   TYPE ZURO_CHECK,
*             AORN   TYPE ZURO_CHECK,
*             AHEN   TYPE ZURO_CHECK,
*             APRN   TYPE ZURO_CHECK,
*             AHAN   TYPE ZURO_CHECK,
*             ASPN   TYPE ZURO_CHECK,
*             AFISSN TYPE ZURO_CHECK,
*             AFISTN TYPE ZURO_CHECK,
*             AGRN   TYPE ZURO_CHECK,
*             ATNEN  TYPE ZURO_CHECK,
*             ABLN   TYPE ZURO_CHECK,
*             AMUN   TYPE ZURO_CHECK,
*             LNEN   TYPE ZURO_CHECK,
*             LXIN   TYPE ZURO_CHECK,
*             LGRN   TYPE ZURO_CHECK,
*             AABF   TYPE ZCHAR1000,
*             LABF   TYPE ZCHAR1000,
*             SINY   TYPE ZURO_CHECK,
*             SULY   TYPE ZURO_CHECK,
*             SSWY   TYPE ZURO_CHECK,
*             SNAY   TYPE ZURO_CHECK,
*             SVAY   TYPE ZURO_CHECK,
*             SWOY   TYPE ZURO_CHECK,
*             SSKY   TYPE ZURO_CHECK,
*             SINDY  TYPE ZURO_CHECK,
*             SSUY   TYPE ZURO_CHECK,
*             BINY   TYPE ZURO_CHECK,
*             BSYY   TYPE ZURO_CHECK,
*             BSKY   TYPE ZURO_CHECK,
*             BNIY   TYPE ZURO_CHECK,
*             BPAY   TYPE ZURO_CHECK,
*             BBRY   TYPE ZURO_CHECK,
*             BTEY   TYPE ZURO_CHECK,
*             SINN   TYPE ZURO_CHECK,
*             SULN   TYPE ZURO_CHECK,
*             SSWN   TYPE ZURO_CHECK,
*             SNAN   TYPE ZURO_CHECK,
*             SVAN   TYPE ZURO_CHECK,
*             SWON   TYPE ZURO_CHECK,
*             SSKN   TYPE ZURO_CHECK,
*             SINDN  TYPE ZURO_CHECK,
*             SSUN   TYPE ZURO_CHECK,
*             BINN   TYPE ZURO_CHECK,
*             BSYN   TYPE ZURO_CHECK,
*             BSKN   TYPE ZURO_CHECK,
*             BNIN   TYPE ZURO_CHECK,
*             BPAN   TYPE ZURO_CHECK,
*             BBRN   TYPE ZURO_CHECK,
*             BTEN   TYPE ZURO_CHECK,
*             SABF   TYPE ZCHAR1000,
*             BABF   TYPE ZCHAR1000,
*           END OF TY_ROW4_FIELD.
*
*    DATA : IT_ROW1 TYPE STANDARD TABLE OF TY_ROW1_FIELD,
*           WA_ROW1 TYPE TY_ROW1_FIELD,
*           IT_ROW2 TYPE STANDARD TABLE OF TY_ROW2_FIELD,
*           WA_ROW2 TYPE TY_ROW2_FIELD,
*           IT_ROW3 TYPE STANDARD TABLE OF TY_ROW3_FIELD,
*           WA_ROW3 TYPE TY_ROW3_FIELD,
*           IT_ROW4 TYPE STANDARD TABLE OF TY_ROW4_FIELD,
*           WA_ROW4 TYPE TY_ROW4_FIELD.
*
*    TYPES: BEGIN OF TY_ONCOLOGY,
*             OPD_BILL     TYPE ZADM_ID,
*             PATNAME      TYPE ZPATIENT_NAME,
*             DOC_NAME     TYPE ZDOCTORNAME,
*             BILL_DATE    TYPE ZDATE,
*             PAT_AGE      TYPE C LENGTH 50,
*             UHID         TYPE ZADM_ID,
*             GENDER       TYPE ZGENDER,
*             VIST_DATE    TYPE ZDATE,
*             PAYERNAME    TYPE C LENGTH 120,
*             CHIEFTXT     TYPE ZCHAR1000,           "ZCHIEFCOMP,
*             CHIEFVALUE   TYPE ZCHAR1000,
*             PRESENT_TXT  TYPE ZCHAR1000,
*             PRESENT_VAL  TYPE ZCHAR1000,
*             NOPAIN       TYPE  C LENGTH 1,
*             PAIN         TYPE C LENGTH 1,
*             PAIN_SCORE   TYPE ZPAINSCORE,
*             PMD_NO       TYPE C LENGTH 1,
*             PMD_YES      TYPE C LENGTH 1,
*             PAST_MEDI    TYPE ZCHAR1000,
*             FAMILY_HIST  TYPE ZCHAR1000,
*             SOCIAL_HIST  TYPE ZCHAR1000,
*             CURRENT_MEDI TYPE ZCHAR1000,
*             BP           TYPE ZVITAL_SG,
*             TEMP         TYPE ZVITAL_SG,
*             RESP         TYPE ZVITAL_SG,
*             HEIGHT       TYPE ZVITAL_SG,
*             WEIGHT       TYPE ZVITAL_SG,
*             PULSE        TYPE ZVITAL_SG,
*             RHYTHM       TYPE ZVITAL_SG,
*             CHAR         TYPE ZVITAL_SG,
*             GENAPP       TYPE ZCHAR1000,
*             PDFD         TYPE ZCHAR1000,
*             INV_PLAN     TYPE ZCHAR1000,
*             MEDI_ADV     TYPE ZCHAR1000,
*             HR_YES       TYPE C LENGTH 1,
*             HR_NO        TYPE C LENGTH 1,
*             ELOS         TYPE  ZTREAT_EXTM_LEN,
*             SIGNATURE    TYPE ZATTACH,
*             CURR_DATE    TYPE DATUM,
*             CURR_TIME    TYPE UZEIT,
*             ROW1_FIELD   TYPE STANDARD TABLE OF TY_ROW1_FIELD WITH NON-UNIQUE DEFAULT KEY,
*             ROW2_FIELD   TYPE STANDARD TABLE OF TY_ROW2_FIELD WITH NON-UNIQUE DEFAULT KEY,
*             ROW3_FIELD   TYPE STANDARD TABLE OF TY_ROW3_FIELD WITH NON-UNIQUE DEFAULT KEY,
*             ROW4_FIELD   TYPE STANDARD TABLE OF TY_ROW4_FIELD WITH NON-UNIQUE DEFAULT KEY,
*           END OF TY_ONCOLOGY.
*
*    DATA : IT_XML TYPE STANDARD TABLE OF TY_ONCOLOGY,
*           WA_XML TYPE TY_ONCOLOGY.

    TYPES: BEGIN OF ty_row1_field,
             cory  TYPE zuro_check,
             cogy  TYPE zuro_check,
             cooby TYPE zuro_check,
             coey  TYPE zuro_check,
             cocy  TYPE zuro_check,
             cody  TYPE zuro_check,
             corn  TYPE zuro_check,
             cogn  TYPE zuro_check,
             coobn TYPE zuro_check,
             coen  TYPE zuro_check,
             cocn  TYPE zuro_check,
             codn  TYPE zuro_check,
             coabf TYPE zchar1000,
             eoth  TYPE zchar1000,
             epiy  TYPE zuro_check,
             epty  TYPE zuro_check,
             ejay  TYPE zuro_check,
             epey  TYPE zuro_check,
             epin  TYPE zuro_check,
             eptn  TYPE zuro_check,
             ejan  TYPE zuro_check,
             epen  TYPE zuro_check,
             eyabf TYPE zchar1000,
           END OF ty_row1_field.

    TYPES: BEGIN OF ty_row2_field,
             thliy TYPE zuro_check,
             thory TYPE zuro_check,
             thsay TYPE zuro_check,
             thphy TYPE zuro_check,
             thbly TYPE zuro_check,
             thswy TYPE zuro_check,
             thlin TYPE zuro_check,
             thorn TYPE zuro_check,
             thsan TYPE zuro_check,
             thphn TYPE zuro_check,
             thbln TYPE zuro_check,
             thswn TYPE zuro_check,
             thabf TYPE zchar1000,
             reefy TYPE zuro_check,
             reasy TYPE zuro_check,
             repey TYPE zuro_check,
             rechy TYPE zuro_check,
             ggeny TYPE zuro_check,
             gepry TYPE zuro_check,
             reefn TYPE zuro_check,
             reasn TYPE zuro_check,
             repen TYPE zuro_check,
             rechn TYPE zuro_check,
             ggenn TYPE zuro_check,
             geprn TYPE zuro_check,
             reabf TYPE zchar1000,
             geabf TYPE zchar1000,
           END OF ty_row2_field.

    TYPES: BEGIN OF ty_row3_field,
             ntey   TYPE zuro_check,
             nmay   TYPE zuro_check,
             ntry   TYPE zuro_check,
             nthy   TYPE zuro_check,
             nnoy   TYPE zuro_check,
             nnesy  TYPE zuro_check,  " Note: Field name mismatch - transformation uses NNEY/NNEN
             nmoy   TYPE zuro_check,
             nbry   TYPE zuro_check,
             pory   TYPE zuro_check,
             papy   TYPE zuro_check,
             piny   TYPE zuro_check,
             nten   TYPE zuro_check,
             nman   TYPE zuro_check,
             ntrn   TYPE zuro_check,
             nthn   TYPE zuro_check,
             nnon   TYPE zuro_check,
             nnesn  TYPE zuro_check,  " Note: Field name mismatch - transformation uses NNEN
             nmon   TYPE zuro_check,
             nbrn   TYPE zuro_check,
             porn   TYPE zuro_check,
             papn   TYPE zuro_check,
             pinn   TYPE zuro_check,
             nabf   TYPE zchar1000,
             pabf   TYPE zchar1000,
             capey  TYPE zuro_check,
             cacay  TYPE zuro_check,
             capary TYPE zuro_check,
             maby   TYPE zuro_check,
             mdiy   TYPE zuro_check,
             mway   TYPE zuro_check,
             mdey   TYPE zuro_check,
             mliy   TYPE zuro_check,
             nucoy  TYPE zuro_check,
             nuaby  TYPE zuro_check,
             capen  TYPE zuro_check,
             cacan  TYPE zuro_check,
             caparn TYPE zuro_check,
             mabn   TYPE zuro_check,
             mdin   TYPE zuro_check,
             mwan   TYPE zuro_check,
             mden   TYPE zuro_check,
             mlin   TYPE zuro_check,
             nucon  TYPE zuro_check,
             nuabn  TYPE zuro_check,
             caabf  TYPE zchar1000,
             mabf   TYPE zchar1000,
             nuabf  TYPE zchar1000,
           END OF ty_row3_field.

    TYPES: BEGIN OF ty_row4_field,
             lyoth  TYPE zchar1000,
             adiy   TYPE zuro_check,
             asoy   TYPE zuro_check,
             amay   TYPE zuro_check,
             atey   TYPE zuro_check,
             aboy   TYPE zuro_check,
             aory   TYPE zuro_check,
             ahey   TYPE zuro_check,
             apry   TYPE zuro_check,
             ahay   TYPE zuro_check,
             aspy   TYPE zuro_check,
             afissy TYPE zuro_check,  " Note: Field name mismatch - transformation uses AFIY/AFIN
             afisty TYPE zuro_check,  " Note: Field name mismatch - transformation uses AFIY/AFIN
             agry   TYPE zuro_check,
             atney  TYPE zuro_check,  " Note: Field name mismatch - transformation uses ATNY/ATNN
             ably   TYPE zuro_check,
             amuy   TYPE zuro_check,
             lney   TYPE zuro_check,
             lxiy   TYPE zuro_check,
             lgry   TYPE zuro_check,
             adin   TYPE zuro_check,
             ason   TYPE zuro_check,
             aman   TYPE zuro_check,
             aten   TYPE zuro_check,
             abon   TYPE zuro_check,
             aorn   TYPE zuro_check,
             ahen   TYPE zuro_check,
             aprn   TYPE zuro_check,
             ahan   TYPE zuro_check,
             aspn   TYPE zuro_check,
             afissn TYPE zuro_check,  " Note: Field name mismatch - transformation uses AFIN
             afistn TYPE zuro_check,  " Note: Field name mismatch - transformation uses AFIN
             agrn   TYPE zuro_check,
             atnen  TYPE zuro_check,  " Note: Field name mismatch - transformation uses ATNN
             abln   TYPE zuro_check,
             amun   TYPE zuro_check,
             lnen   TYPE zuro_check,
             lxin   TYPE zuro_check,
             lgrn   TYPE zuro_check,
             aabf   TYPE zchar1000,
             labf   TYPE zchar1000,
             siny   TYPE zuro_check,
             suly   TYPE zuro_check,
             sswy   TYPE zuro_check,
             snay   TYPE zuro_check,
             svay   TYPE zuro_check,
             swoy   TYPE zuro_check,
             ssky   TYPE zuro_check,
             sindy  TYPE zuro_check,
             ssuy   TYPE zuro_check,
             biny   TYPE zuro_check,
             bsyy   TYPE zuro_check,
             bsky   TYPE zuro_check,
             bniy   TYPE zuro_check,
             bpay   TYPE zuro_check,
             bbry   TYPE zuro_check,
             btey   TYPE zuro_check,
             sinn   TYPE zuro_check,
             suln   TYPE zuro_check,
             sswn   TYPE zuro_check,
             snan   TYPE zuro_check,
             svan   TYPE zuro_check,
             swon   TYPE zuro_check,
             sskn   TYPE zuro_check,
             sindn  TYPE zuro_check,
             ssun   TYPE zuro_check,
             binn   TYPE zuro_check,
             bsyn   TYPE zuro_check,
             bskn   TYPE zuro_check,
             bnin   TYPE zuro_check,
             bpan   TYPE zuro_check,
             bbrn   TYPE zuro_check,
             bten   TYPE zuro_check,
             sabf   TYPE zchar1000,
             babf   TYPE zchar1000,
           END OF ty_row4_field.

    " Additional structures needed for transformation
    TYPES: BEGIN OF ty_med_item,
             med_name  TYPE zchar1000,
             med_route TYPE zchar1000,
             med_fre   TYPE zchar1000,
             med_valu  TYPE zchar1000,
             med_dur   TYPE zchar1000,
             med_when  TYPE zchar1000,
           END OF ty_med_item.

    TYPES: BEGIN OF ty_note_item,
             notetxt   TYPE zchar1000,
             notevalue TYPE zchar1000,
           END OF ty_note_item.

    DATA : it_row1 TYPE STANDARD TABLE OF ty_row1_field,
           wa_row1 TYPE ty_row1_field,
           it_row2 TYPE STANDARD TABLE OF ty_row2_field,
           wa_row2 TYPE ty_row2_field,
           it_row3 TYPE STANDARD TABLE OF ty_row3_field,
           wa_row3 TYPE ty_row3_field,
           it_row4 TYPE STANDARD TABLE OF ty_row4_field,
           wa_row4 TYPE ty_row4_field.

    " Additional data declarations for transformation compatibility
    DATA : it_med_items  TYPE STANDARD TABLE OF ty_med_item,
           wa_med_item   TYPE ty_med_item,
           it_note_items TYPE STANDARD TABLE OF ty_note_item,
           wa_note_item  TYPE ty_note_item.

    TYPES: BEGIN OF ty_oncology,
             opd_bill              TYPE zadm_id,
             patname               TYPE string,
             doc_name              TYPE zdoctorname,
             bill_date             TYPE zdate,
             pat_age               TYPE c LENGTH 50,
             uhid                  TYPE zadm_id,
             gender                TYPE zgender,
             vist_date             TYPE zdate,
             payername             TYPE c LENGTH 120,
             chieftxt              TYPE zchar1000,
             chiefvalue            TYPE zchar1000,
             present_txt           TYPE zchar1000,
             present_val           TYPE zchar1000,
             allergy               TYPE zchar1000,  " Note: Missing in original structure
             nopain                TYPE  c LENGTH 1,
             pain                  TYPE c LENGTH 1,
             pain_score            TYPE zpainscore,
             pmd_no                TYPE c LENGTH 1,
             pmd_yes               TYPE c LENGTH 1,
             past_medi             TYPE zchar1000,
             family_hist           TYPE zchar1000,
             social_hist           TYPE zchar1000,
             current_medi          TYPE zchar1000,
             bp                    TYPE zvital_sg,
             temp                  TYPE zvital_sg,
             resp                  TYPE zvital_sg,
             height                TYPE zvital_sg,
             weight                TYPE zvital_sg,
             pulse                 TYPE zvital_sg,
             rhythm                TYPE zvital_sg,
             char                  TYPE zvital_sg,
             phynote               TYPE string,
             genapp                TYPE zchar1000,
             devlop_his            TYPE string,
             nutrition             TYPE string,
             others                TYPE string,
             follow_date           TYPE zdate,      " Note: Missing in original structure
             remarks               TYPE zchar1000,  " Note: Missing in original structure
             pdfd                  TYPE zchar1000,
             inv_plan              TYPE zchar1000,
             medi_adv              TYPE zchar1000,
             hr_yes                TYPE c LENGTH 1,
             hr_no                 TYPE c LENGTH 1,
             elos                  TYPE  zchar1000, "Added Data Element By Avik Sur 01.04.2026
             docname2              TYPE zdoctorname,  " Note: Missing in original structure
             doc_degree            TYPE zchar1000,    " Note: Missing in original structure
             doc_reg               TYPE zchar1000,    " Note: Missing in original structure
             signature             TYPE zattach,
             curr_date             TYPE datum,
             curr_time             TYPE uzeit,
             " Table references for transformation loops
             constitutional_items  TYPE STANDARD TABLE OF ty_row1_field WITH NON-UNIQUE DEFAULT KEY,
             eyes_items            TYPE STANDARD TABLE OF ty_row1_field WITH NON-UNIQUE DEFAULT KEY,
             throat_items          TYPE STANDARD TABLE OF ty_row2_field WITH NON-UNIQUE DEFAULT KEY,
             respiratory_items     TYPE STANDARD TABLE OF ty_row2_field WITH NON-UNIQUE DEFAULT KEY,
             genitourinary_items   TYPE STANDARD TABLE OF ty_row2_field WITH NON-UNIQUE DEFAULT KEY,
             neck_items            TYPE STANDARD TABLE OF ty_row3_field WITH NON-UNIQUE DEFAULT KEY,
             cardiovascular_items  TYPE STANDARD TABLE OF ty_row3_field WITH NON-UNIQUE DEFAULT KEY,
             abdomen_items         TYPE STANDARD TABLE OF ty_row4_field WITH NON-UNIQUE DEFAULT KEY,
             musculoskeletal_items TYPE STANDARD TABLE OF ty_row3_field WITH NON-UNIQUE DEFAULT KEY,
             neurologic_items      TYPE STANDARD TABLE OF ty_row3_field WITH NON-UNIQUE DEFAULT KEY,
             breast_items          TYPE STANDARD TABLE OF ty_row4_field WITH NON-UNIQUE DEFAULT KEY,
             lymphatic_items       TYPE STANDARD TABLE OF ty_row4_field WITH NON-UNIQUE DEFAULT KEY,
             skin_items            TYPE STANDARD TABLE OF ty_row4_field WITH NON-UNIQUE DEFAULT KEY,
             psychiatric_items     TYPE STANDARD TABLE OF ty_row3_field WITH NON-UNIQUE DEFAULT KEY,
             med_items             TYPE STANDARD TABLE OF ty_med_item WITH NON-UNIQUE DEFAULT KEY,
             note                  TYPE STANDARD TABLE OF ty_note_item WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_oncology.

    DATA : it_xml TYPE STANDARD TABLE OF ty_oncology,
           wa_xml TYPE ty_oncology.


    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.


    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.
    DATA: lv_cdate TYPE datum .
    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).


    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
    ENTITY zhims_i_zopd_oncology ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_oncology).

    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
    ENTITY zhims_i_zopd_oncology BY \_med
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_med_pdf).

    LOOP AT it_oncology ASSIGNING FIELD-SYMBOL(<fs_opd_oncology_pdf>).

      SELECT SINGLE * FROM zhims_i_zopd_nursing_station
      WHERE opdbill = @<fs_opd_oncology_pdf>-opdbill
      INTO @DATA(ls_nurs_detl).

      SELECT SINGLE * FROM zopd_bill
      WHERE opd_bill = @<fs_opd_oncology_pdf>-opdbill
      INTO @DATA(ls_payer).

      SELECT SINGLE * FROM zclinic_book
      WHERE opd_id = @<fs_opd_oncology_pdf>-opdbill
      AND doctorid = @<fs_opd_oncology_pdf>-doctorid
      INTO @DATA(ls_clinic).

      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_opd_oncology_pdf>-patientid
      INTO  @DATA(ls_patreg).


      DATA(obj_class) = NEW zdate_to_age(  ).



      SHIFT ls_patreg-zage LEFT DELETING LEADING '0'.
      IF ls_patreg-zdob IS NOT INITIAL.
        lv_cdate = sys_date.
        obj_class->date_to_age( EXPORTING i_from_date = ls_patreg-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
        e_year = e_years.
        e_month = e_months.
        e_day = e_days.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-pat_age SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE ls_patreg-zage ls_patreg-zage_unit INTO wa_xml-pat_age SEPARATED BY space.
      ENDIF.
      CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO wa_xml-patname SEPARATED BY space.
      wa_xml-payername         = ls_payer-payername.
      wa_xml-opd_bill          = <fs_opd_oncology_pdf>-opdbill.
*      wa_xml-patname           = ls_payer-pat_name.
      wa_xml-doc_name          = ls_clinic-docname.
      wa_xml-bill_date         = ls_payer-zdate.
      wa_xml-uhid              = <fs_opd_oncology_pdf>-patientid.
      wa_xml-gender            = ls_patreg-zgender.
      wa_xml-vist_date         = ls_clinic-book_date.

      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_opd_oncology_pdf>-zcreatedby INTO @wa_xml-signature.

      IF <fs_opd_oncology_pdf>-chiefcomp IS NOT INITIAL.
        wa_xml-chieftxt = 'Chief Complaint'.
        wa_xml-chiefvalue  = <fs_opd_oncology_pdf>-chiefcomp.
      ENDIF.
      IF <fs_opd_oncology_pdf>-histprill IS NOT INITIAL.
        wa_xml-present_txt = 'History of Present Illness'.
        wa_xml-present_val  = <fs_opd_oncology_pdf>-histprill.
      ENDIF.

      IF <fs_opd_oncology_pdf>-painscrn = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_score    = <fs_opd_oncology_pdf>-painscore.
      ELSEIF <fs_opd_oncology_pdf>-painscrn = 'NO'.
        wa_xml-nopain        = '1'.
        wa_xml-pain          = '0'.
      ENDIF.

*************************************************
** Added code by Avik Sur
      IF <fs_opd_oncology_pdf>-painmanage = 'YES'.
        wa_xml-pmd_no      = '0'.
        wa_xml-pmd_yes      = '1'.
      ELSEIF  <fs_opd_oncology_pdf>-painmanage = 'NO'.
        wa_xml-pmd_no      = '1'.
        wa_xml-pmd_yes      = '0'.
      ENDIF.
** Added code by Avik Sur
*************************************************


      wa_xml-past_medi     = <fs_opd_oncology_pdf>-pamedhist.
      wa_xml-family_hist   = <fs_opd_oncology_pdf>-famiyhist.
      wa_xml-social_hist   = <fs_opd_oncology_pdf>-socialhist.

      wa_xml-current_medi  = <fs_opd_oncology_pdf>-currmed.

      wa_xml-pulse         = <fs_opd_oncology_pdf>-phypulse .
      wa_xml-bp            = <fs_opd_oncology_pdf>-phybp.
      wa_xml-resp          = <fs_opd_oncology_pdf>-phyres.
      wa_xml-rhythm        = <fs_opd_oncology_pdf>-phyreh.
*      wa_xml-height        = <fs_opd_urology_pdf>-phy_height.
*      wa_xml-weight        = <fs_opd_urology_pdf>-phy_weight.
      wa_xml-temp          = <fs_opd_oncology_pdf>-phytemp.
      wa_xml-phynote = <fs_opd_oncology_pdf>-phynote.
      wa_xml-genapp          = <fs_opd_oncology_pdf>-genappear.
      wa_xml-nutrition = <fs_opd_oncology_pdf>-nutrition.
      wa_xml-devlop_his = <fs_opd_oncology_pdf>-development.
      wa_xml-others = <fs_opd_oncology_pdf>-prognosis.

*      IF <FS_OPD_ONCOLOGY_PDF>-CONSREC = 'YES'.                   """CONSTITUTIONAL"""
*        WA_ROW1-CORY = <FS_OPD_ONCOLOGY_PDF>-CONSREC.
*      ELSE.
*        WA_ROW1-CORN = <FS_OPD_ONCOLOGY_PDF>-CONSREC.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CONSGEN = 'YES'.                   """CONSTITUTIONAL"""
*        WA_ROW1-COGY = <FS_OPD_ONCOLOGY_PDF>-CONSGEN.
*      ELSE.
*        WA_ROW1-COGN = <FS_OPD_ONCOLOGY_PDF>-CONSGEN.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CONSOBES = 'YES'.                   """CONSTITUTIONAL"""
*        WA_ROW1-COOBY = <FS_OPD_ONCOLOGY_PDF>-CONSOBES.
*      ELSE.
*        WA_ROW1-COOBN = <FS_OPD_ONCOLOGY_PDF>-CONSOBES.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CONSEMA = 'YES'.                   """CONSTITUTIONAL"""
*        WA_ROW1-COEY = <FS_OPD_ONCOLOGY_PDF>-CONSEMA.
*      ELSE.
*        WA_ROW1-COEN = <FS_OPD_ONCOLOGY_PDF>-CONSEMA.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CONSCONV = 'YES'.                   """CONSTITUTIONAL"""
*        WA_ROW1-COCY = <FS_OPD_ONCOLOGY_PDF>-CONSCONV.
*      ELSE.
*        WA_ROW1-COCN = <FS_OPD_ONCOLOGY_PDF>-CONSCONV.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CONSDEFO = 'YES'.                   """CONSTITUTIONAL"""
*        WA_ROW1-CODY = <FS_OPD_ONCOLOGY_PDF>-CONSDEFO.
*      ELSE.
*        WA_ROW1-CODN = <FS_OPD_ONCOLOGY_PDF>-CONSDEFO.
*      ENDIF.
*      WA_ROW1-COABF = <FS_OPD_ONCOLOGY_PDF>-CONSAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-EYESPINK = 'YES'.                   """EYES"""
*        WA_ROW1-EPIY = <FS_OPD_ONCOLOGY_PDF>-EYESPINK.
*      ELSE.
*        WA_ROW1-EPIN = <FS_OPD_ONCOLOGY_PDF>-EYESPINK.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-EYESPTOS = 'YES'.                   """EYES"""
*        WA_ROW1-EPTY = <FS_OPD_ONCOLOGY_PDF>-EYESPTOS.
*      ELSE.
*        WA_ROW1-EPTY = <FS_OPD_ONCOLOGY_PDF>-EYESPTOS.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-EYESJAUN = 'YES'.                   """EYES"""
*        WA_ROW1-EJAY = <FS_OPD_ONCOLOGY_PDF>-EYESJAUN.
*      ELSE.
*        WA_ROW1-EJAN = <FS_OPD_ONCOLOGY_PDF>-EYESJAUN.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-EYESPER = 'YES'.                    """EYES"""
*        WA_ROW1-EPEY = <FS_OPD_ONCOLOGY_PDF>-EYESPER.
*      ELSE.
*        WA_ROW1-EPEN = <FS_OPD_ONCOLOGY_PDF>-EYESPER.
*      ENDIF.
*      WA_ROW1-EYABF = <FS_OPD_ONCOLOGY_PDF>-EYESAB.
*      WA_ROW1-EOTH = <FS_OPD_ONCOLOGY_PDF>-EYESOTH.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-THORLIP = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
*        WA_ROW2-THLIY = <FS_OPD_ONCOLOGY_PDF>-THORLIP.
*      ELSE.
*        WA_ROW2-THLIN = <FS_OPD_ONCOLOGY_PDF>-THORLIP.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-THORORAL = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
*        WA_ROW2-THORY = <FS_OPD_ONCOLOGY_PDF>-THORORAL.
*      ELSE.
*        WA_ROW2-THORN = <FS_OPD_ONCOLOGY_PDF>-THORORAL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-THORSALI = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
*        WA_ROW2-THORY = <FS_OPD_ONCOLOGY_PDF>-THORSALI.
*      ELSE.
*        WA_ROW2-THORN = <FS_OPD_ONCOLOGY_PDF>-THORSALI.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-THORPHAR = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
*        WA_ROW2-THPHY = <FS_OPD_ONCOLOGY_PDF>-THORPHAR.
*      ELSE.
*        WA_ROW2-THPHN = <FS_OPD_ONCOLOGY_PDF>-THORPHAR.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-THORBLEED = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
*        WA_ROW2-THBLY = <FS_OPD_ONCOLOGY_PDF>-THORBLEED.
*      ELSE.
*        WA_ROW2-THBLN = <FS_OPD_ONCOLOGY_PDF>-THORBLEED.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-THORSWEL = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
*        WA_ROW2-THSWY = <FS_OPD_ONCOLOGY_PDF>-THORSWEL.
*      ELSE.
*        WA_ROW2-THSWN = <FS_OPD_ONCOLOGY_PDF>-THORSWEL.
*      ENDIF.
*      WA_ROW2-THABF = <FS_OPD_ONCOLOGY_PDF>-THORAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-RESPEFFORT = 'YES'.                    """RESPIRATORY"""
*        WA_ROW2-REEFY = <FS_OPD_ONCOLOGY_PDF>-RESPEFFORT.
*      ELSE.
*        WA_ROW2-REEFN = <FS_OPD_ONCOLOGY_PDF>-RESPEFFORT.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-RESPAUSULT = 'YES'.                    """RESPIRATORY"""
*        WA_ROW2-REASY = <FS_OPD_ONCOLOGY_PDF>-RESPAUSULT.
*      ELSE.
*        WA_ROW2-REASN = <FS_OPD_ONCOLOGY_PDF>-RESPAUSULT.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-RESPPERC = 'YES'.                    """RESPIRATORY"""
*        WA_ROW2-REPEY = <FS_OPD_ONCOLOGY_PDF>-RESPPERC.
*      ELSE.
*        WA_ROW2-REPEN = <FS_OPD_ONCOLOGY_PDF>-RESPPERC.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-RESPCHEST = 'YES'.                    """RESPIRATORY"""
*        WA_ROW2-RECHY = <FS_OPD_ONCOLOGY_PDF>-RESPCHEST.
*      ELSE.
*        WA_ROW2-RECHN = <FS_OPD_ONCOLOGY_PDF>-RESPCHEST.
*      ENDIF.
*      WA_ROW2-REABF = <FS_OPD_ONCOLOGY_PDF>-RESPAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-GENTOGENIT = 'YES'.                    """GENITOURINARY"""
*        WA_ROW2-GGENY = <FS_OPD_ONCOLOGY_PDF>-GENTOGENIT.
*      ELSE.
*        WA_ROW2-GGENN = <FS_OPD_ONCOLOGY_PDF>-GENTOGENIT.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-GENITPROS = 'YES'.                    """GENITOURINARY"""
*        WA_ROW2-GEPRY = <FS_OPD_ONCOLOGY_PDF>-GENITPROS.
*      ELSE.
*        WA_ROW2-GEPRN = <FS_OPD_ONCOLOGY_PDF>-GENITPROS.
*      ENDIF.
*      WA_ROW2-GEABF = <FS_OPD_ONCOLOGY_PDF>-GENITAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKTEND = 'YES'.                    """NECK"""
*        WA_ROW3-NTEY = <FS_OPD_ONCOLOGY_PDF>-NECKTEND.
*      ELSE.
*        WA_ROW3-NTEN = <FS_OPD_ONCOLOGY_PDF>-NECKTEND.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKMASS = 'YES'.                    """NECK"""
*        WA_ROW3-NMAY = <FS_OPD_ONCOLOGY_PDF>-NECKMASS.
*      ELSE.
*        WA_ROW3-NMAN = <FS_OPD_ONCOLOGY_PDF>-NECKMASS.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKTRACH = 'YES'.                   """NECK"""
*        WA_ROW3-NTRY = <FS_OPD_ONCOLOGY_PDF>-NECKTRACH.
*      ELSE.
*        WA_ROW3-NTRN = <FS_OPD_ONCOLOGY_PDF>-NECKTRACH.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKTHYRO = 'YES'.                   """NECK"""
*        WA_ROW3-NTHY = <FS_OPD_ONCOLOGY_PDF>-NECKTHYRO.
*      ELSE.
*        WA_ROW3-NTHN = <FS_OPD_ONCOLOGY_PDF>-NECKTHYRO.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKNODULES = 'YES'.                  """NECK"""
*        WA_ROW3-NNOY = <FS_OPD_ONCOLOGY_PDF>-NECKNODULES.
*      ELSE.
*        WA_ROW3-NNON = <FS_OPD_ONCOLOGY_PDF>-NECKNODULES.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKTENDERNESS = 'YES'.               """NECK"""
*        WA_ROW3-NNESY = <FS_OPD_ONCOLOGY_PDF>-NECKTENDERNESS.
*      ELSE.
*        WA_ROW3-NNESN = <FS_OPD_ONCOLOGY_PDF>-NECKTENDERNESS.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKMOV = 'YES'.                      """NECK"""
*        WA_ROW3-NMOY = <FS_OPD_ONCOLOGY_PDF>-NECKMOV.
*      ELSE.
*        WA_ROW3-NMON = <FS_OPD_ONCOLOGY_PDF>-NECKMOV.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NECKBRUITS = 'YES'.                   """NECK"""
*        WA_ROW3-NBRY = <FS_OPD_ONCOLOGY_PDF>-NECKBRUITS.
*      ELSE.
*        WA_ROW3-NBRN = <FS_OPD_ONCOLOGY_PDF>-NECKBRUITS.
*      ENDIF.
*      WA_ROW3-NABF = <FS_OPD_ONCOLOGY_PDF>-NECKAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-PSYCORIEN = 'YES'.                   """PSYCHIATRIC"""
*        WA_ROW3-PORY = <FS_OPD_ONCOLOGY_PDF>-PSYCORIEN.
*      ELSE.
*        WA_ROW3-PORN = <FS_OPD_ONCOLOGY_PDF>-PSYCORIEN.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-PSYCAPPRO = 'YES'.                   """PSYCHIATRIC"""
*        WA_ROW3-PAPY = <FS_OPD_ONCOLOGY_PDF>-PSYCAPPRO.
*      ELSE.
*        WA_ROW3-PAPN = <FS_OPD_ONCOLOGY_PDF>-PSYCAPPRO.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-PSYCINTACT = 'YES'.                   """PSYCHIATRIC"""
*        WA_ROW3-PINY = <FS_OPD_ONCOLOGY_PDF>-PSYCINTACT.
*      ELSE.
*        WA_ROW3-PINN = <FS_OPD_ONCOLOGY_PDF>-PSYCINTACT.
*      ENDIF.
*      WA_ROW3-PABF = <FS_OPD_ONCOLOGY_PDF>-PSYCAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-CARDPEDAL = 'YES'.                   """CARDIOVASCULAR"""
*        WA_ROW3-CAPEY = <FS_OPD_ONCOLOGY_PDF>-CARDPEDAL.
*      ELSE.
*        WA_ROW3-CAPEN = <FS_OPD_ONCOLOGY_PDF>-CARDPEDAL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CARDCAROT = 'YES'.                   """CARDIOVASCULAR"""
*        WA_ROW3-CACAY = <FS_OPD_ONCOLOGY_PDF>-CARDCAROT.
*      ELSE.
*        WA_ROW3-CACAN = <FS_OPD_ONCOLOGY_PDF>-CARDCAROT.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-CARDPERI = 'YES'.                   """CARDIOVASCULAR"""
*        WA_ROW3-CAPARY = <FS_OPD_ONCOLOGY_PDF>-CARDPERI.
*      ELSE.
*        WA_ROW3-CAPARN = <FS_OPD_ONCOLOGY_PDF>-CARDPERI.
*      ENDIF.
*      WA_ROW3-CAABF = <FS_OPD_ONCOLOGY_PDF>-CARDAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-MUSCABNORG = 'YES'.                   """MUSCULOSKELETAL"""
*        WA_ROW3-MABY = <FS_OPD_ONCOLOGY_PDF>-MUSCABNORG.
*      ELSE.
*        WA_ROW3-MABN = <FS_OPD_ONCOLOGY_PDF>-MUSCABNORG.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-MUSCDIGITAL = 'YES'.                   """MUSCULOSKELETAL"""
*        WA_ROW3-MDIY = <FS_OPD_ONCOLOGY_PDF>-MUSCDIGITAL.
*      ELSE.
*        WA_ROW3-MDIN = <FS_OPD_ONCOLOGY_PDF>-MUSCDIGITAL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-MUSCWAST = 'YES'.                   """MUSCULOSKELETAL"""
*        WA_ROW3-MWAY = <FS_OPD_ONCOLOGY_PDF>-MUSCWAST.
*      ELSE.
*        WA_ROW3-MWAN = <FS_OPD_ONCOLOGY_PDF>-MUSCWAST.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-MUSCDEFO = 'YES'.                   """MUSCULOSKELETAL"""
*        WA_ROW3-MDEY = <FS_OPD_ONCOLOGY_PDF>-MUSCDEFO.
*      ELSE.
*        WA_ROW3-MDEN = <FS_OPD_ONCOLOGY_PDF>-MUSCDEFO.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-MUSCLIMIT = 'YES'.                   """MUSCULOSKELETAL"""
*        WA_ROW3-MLIY = <FS_OPD_ONCOLOGY_PDF>-MUSCLIMIT.
*      ELSE.
*        WA_ROW3-MLIN = <FS_OPD_ONCOLOGY_PDF>-MUSCLIMIT.
*      ENDIF.
*      WA_ROW3-MABF = <FS_OPD_ONCOLOGY_PDF>-MUSCAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-NEURCONS = 'YES'.                       """NEUROLOGIC"""
*        WA_ROW3-NUCOY = <FS_OPD_ONCOLOGY_PDF>-NEURCONS.
*      ELSE.
*        WA_ROW3-NUCON = <FS_OPD_ONCOLOGY_PDF>-NEURCONS.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-NEURABNORGAS = 'YES'.                   """NEUROLOGIC"""
*        WA_ROW3-NUABY = <FS_OPD_ONCOLOGY_PDF>-NEURABNORGAS.
*      ELSE.
*        WA_ROW3-NUABN = <FS_OPD_ONCOLOGY_PDF>-NEURABNORGAS.
*      ENDIF.
*      WA_ROW3-NUABF = <FS_OPD_ONCOLOGY_PDF>-NEURAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDODIST = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ADIY = <FS_OPD_ONCOLOGY_PDF>-ABDODIST.
*      ELSE.
*        WA_ROW4-ADIN = <FS_OPD_ONCOLOGY_PDF>-ABDODIST.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOSOFT = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ASOY = <FS_OPD_ONCOLOGY_PDF>-ABDOSOFT.
*      ELSE.
*        WA_ROW4-ASON = <FS_OPD_ONCOLOGY_PDF>-ABDOSOFT.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOMASS = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AMAY = <FS_OPD_ONCOLOGY_PDF>-ABDOMASS.
*      ELSE.
*        WA_ROW4-AMAN = <FS_OPD_ONCOLOGY_PDF>-ABDOMASS.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOTEND = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ATEY = <FS_OPD_ONCOLOGY_PDF>-ABDOTEND.
*      ELSE.
*        WA_ROW4-ATEN = <FS_OPD_ONCOLOGY_PDF>-ABDOTEND.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOBOWEL = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ABOY = <FS_OPD_ONCOLOGY_PDF>-ABDOBOWEL.
*      ELSE.
*        WA_ROW4-ABON = <FS_OPD_ONCOLOGY_PDF>-ABDOBOWEL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOORGAN = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AORY = <FS_OPD_ONCOLOGY_PDF>-ABDOORGAN.
*      ELSE.
*        WA_ROW4-AORN = <FS_OPD_ONCOLOGY_PDF>-ABDOORGAN.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOHERN = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AHEY = <FS_OPD_ONCOLOGY_PDF>-ABDOHERN.
*      ELSE.
*        WA_ROW4-AHEN = <FS_OPD_ONCOLOGY_PDF>-ABDOHERN.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOPR = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-APRY = <FS_OPD_ONCOLOGY_PDF>-ABDOPR.
*      ELSE.
*        WA_ROW4-APRN = <FS_OPD_ONCOLOGY_PDF>-ABDOPR.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOHAEM = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AHAY = <FS_OPD_ONCOLOGY_PDF>-ABDOHAEM.
*      ELSE.
*        WA_ROW4-AHAN = <FS_OPD_ONCOLOGY_PDF>-ABDOHAEM.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOSPASM = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ASPY = <FS_OPD_ONCOLOGY_PDF>-ABDOSPASM.
*      ELSE.
*        WA_ROW4-ASPN = <FS_OPD_ONCOLOGY_PDF>-ABDOSPASM.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOFISSU = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AFISSY = <FS_OPD_ONCOLOGY_PDF>-ABDOFISSU.
*      ELSE.
*        WA_ROW4-AFISSN = <FS_OPD_ONCOLOGY_PDF>-ABDOFISSU.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOFIST = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AFISTY = <FS_OPD_ONCOLOGY_PDF>-ABDOFIST.
*      ELSE.
*        WA_ROW4-AFISTN = <FS_OPD_ONCOLOGY_PDF>-ABDOFIST.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOGROW = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AGRY = <FS_OPD_ONCOLOGY_PDF>-ABDOGROW.
*      ELSE.
*        WA_ROW4-AGRN = <FS_OPD_ONCOLOGY_PDF>-ABDOGROW.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOPRTENDER = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ATNEY = <FS_OPD_ONCOLOGY_PDF>-ABDOPRTENDER.
*      ELSE.
*        WA_ROW4-ATNEN = <FS_OPD_ONCOLOGY_PDF>-ABDOPRTENDER.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ANDOBLOOD = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-ABLY = <FS_OPD_ONCOLOGY_PDF>-ANDOBLOOD.
*      ELSE.
*        WA_ROW4-ABLN = <FS_OPD_ONCOLOGY_PDF>-ANDOBLOOD.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-ABDOMUCOUS = 'YES'.                   """ABDOMEN"""
*        WA_ROW4-AMUY = <FS_OPD_ONCOLOGY_PDF>-ABDOMUCOUS.
*      ELSE.
*        WA_ROW4-AMUN = <FS_OPD_ONCOLOGY_PDF>-ABDOMUCOUS.
*      ENDIF.
*      WA_ROW4-AABF = <FS_OPD_ONCOLOGY_PDF>-ABDOAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-LYMPNECK = 'YES'.                   """LYMPHATIC"""
*        WA_ROW4-LNEY = <FS_OPD_ONCOLOGY_PDF>-LYMPNECK.
*      ELSE.
*        WA_ROW4-LNEN = <FS_OPD_ONCOLOGY_PDF>-LYMPNECK.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-LYMPAXILL = 'YES'.                   """LYMPHATIC"""
*        WA_ROW4-LXIY = <FS_OPD_ONCOLOGY_PDF>-LYMPAXILL.
*      ELSE.
*        WA_ROW4-LXIN = <FS_OPD_ONCOLOGY_PDF>-LYMPAXILL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-LYMPGROIN = 'YES'.                   """LYMPHATIC"""
*        WA_ROW4-LGRY = <FS_OPD_ONCOLOGY_PDF>-LYMPGROIN.
*      ELSE.
*        WA_ROW4-LGRN = <FS_OPD_ONCOLOGY_PDF>-LYMPGROIN.
*      ENDIF.
*      WA_ROW4-LABF = <FS_OPD_ONCOLOGY_PDF>-LYMPAB.
*      WA_ROW4-LYOTH = <FS_OPD_ONCOLOGY_PDF>-LYMPOTH.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-SKININSP = 'YES'.                   """SKIN"""
*        WA_ROW4-SINY = <FS_OPD_ONCOLOGY_PDF>-SKININSP.
*      ELSE.
*        WA_ROW4-SINN = <FS_OPD_ONCOLOGY_PDF>-SKININSP.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINULCERS = 'YES'.                   """SKIN"""
*        WA_ROW4-SULY = <FS_OPD_ONCOLOGY_PDF>-SKINULCERS.
*      ELSE.
*        WA_ROW4-SULN = <FS_OPD_ONCOLOGY_PDF>-SKINULCERS.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINSWEL = 'YES'.                   """SKIN"""
*        WA_ROW4-SSWY = <FS_OPD_ONCOLOGY_PDF>-SKINSWEL.
*      ELSE.
*        WA_ROW4-SSWN = <FS_OPD_ONCOLOGY_PDF>-SKINSWEL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINNAIL = 'YES'.                   """SKIN"""
*        WA_ROW4-SNAY = <FS_OPD_ONCOLOGY_PDF>-SKINNAIL.
*      ELSE.
*        WA_ROW4-SNAN = <FS_OPD_ONCOLOGY_PDF>-SKINNAIL.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINVARI = 'YES'.                   """SKIN"""
*        WA_ROW4-SVAY = <FS_OPD_ONCOLOGY_PDF>-SKINVARI.
*      ELSE.
*        WA_ROW4-SVAN = <FS_OPD_ONCOLOGY_PDF>-SKINVARI.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINWOUND = 'YES'.                   """SKIN"""
*        WA_ROW4-SWOY = <FS_OPD_ONCOLOGY_PDF>-SKINWOUND.
*      ELSE.
*        WA_ROW4-SWON = <FS_OPD_ONCOLOGY_PDF>-SKINWOUND.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINPALPA = 'YES'.                   """SKIN"""
*        WA_ROW4-SSKY = <FS_OPD_ONCOLOGY_PDF>-SKINPALPA.
*      ELSE.
*        WA_ROW4-SSKN = <FS_OPD_ONCOLOGY_PDF>-SKINPALPA.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKININDUR = 'YES'.                   """SKIN"""
*        WA_ROW4-SINDY = <FS_OPD_ONCOLOGY_PDF>-SKININDUR.
*      ELSE.
*        WA_ROW4-SINDN = <FS_OPD_ONCOLOGY_PDF>-SKININDUR.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-SKINSUBC = 'YES'.                   """SKIN"""
*        WA_ROW4-SSUY = <FS_OPD_ONCOLOGY_PDF>-SKINSUBC.
*      ELSE.
*        WA_ROW4-SSUN = <FS_OPD_ONCOLOGY_PDF>-SKINSUBC.
*      ENDIF.
*      WA_ROW4-SABF = <FS_OPD_ONCOLOGY_PDF>-SKINAB.
*
*
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASINSP = 'YES'.                   """BREAST"""
*        WA_ROW4-BINY = <FS_OPD_ONCOLOGY_PDF>-BREASINSP.
*      ELSE.
*        WA_ROW4-BINN = <FS_OPD_ONCOLOGY_PDF>-BREASINSP.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASSYMM = 'YES'.                   """BREAST"""
*        WA_ROW4-BSYY = <FS_OPD_ONCOLOGY_PDF>-BREASSYMM.
*      ELSE.
*        WA_ROW4-BSYN = <FS_OPD_ONCOLOGY_PDF>-BREASSYMM.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASSKIN = 'YES'.                   """BREAST"""
*        WA_ROW4-BSKY = <FS_OPD_ONCOLOGY_PDF>-BREASSKIN.
*      ELSE.
*        WA_ROW4-BSKN = <FS_OPD_ONCOLOGY_PDF>-BREASSKIN.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASNIPPLE = 'YES'.                   """BREAST"""
*        WA_ROW4-BNIY = <FS_OPD_ONCOLOGY_PDF>-BREASNIPPLE.
*      ELSE.
*        WA_ROW4-BNIN = <FS_OPD_ONCOLOGY_PDF>-BREASNIPPLE.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASPALP = 'YES'.                   """BREAST"""
*        WA_ROW4-BPAY = <FS_OPD_ONCOLOGY_PDF>-BREASPALP.
*      ELSE.
*        WA_ROW4-BPAN = <FS_OPD_ONCOLOGY_PDF>-BREASPALP.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASLUMP = 'YES'.                   """BREAST"""
*        WA_ROW4-BBRY = <FS_OPD_ONCOLOGY_PDF>-BREASLUMP.
*      ELSE.
*        WA_ROW4-BBRN = <FS_OPD_ONCOLOGY_PDF>-BREASLUMP.
*      ENDIF.
*      IF <FS_OPD_ONCOLOGY_PDF>-BREASTENDER = 'YES'.                   """BREAST"""
*        WA_ROW4-BTEY = <FS_OPD_ONCOLOGY_PDF>-BREASTENDER.
*      ELSE.
*        WA_ROW4-BTEN = <FS_OPD_ONCOLOGY_PDF>-BREASTENDER.
*      ENDIF.
*      WA_ROW4-BABF = <FS_OPD_ONCOLOGY_PDF>-BREASAB.
*
*
*      APPEND WA_ROW1 TO IT_ROW1.
*      CLEAR: WA_ROW1.
*      APPEND WA_ROW2 TO IT_ROW2.
*      CLEAR: WA_ROW2.
*      APPEND WA_ROW3 TO IT_ROW3.
*      CLEAR: WA_ROW3.
*      APPEND WA_ROW4 TO IT_ROW4.
*      CLEAR: WA_ROW4.
*
*      WA_XML-PDFD          = <FS_OPD_ONCOLOGY_PDF>-PROVDIA.
*      WA_XML-INV_PLAN      = <FS_OPD_ONCOLOGY_PDF>-INVSTPL.
*      WA_XML-MEDI_ADV      = <FS_OPD_ONCOLOGY_PDF>-MAINTREAT.
*      IF <FS_OPD_ONCOLOGY_PDF>-HOSREQ = 'YES'.
*        WA_XML-HR_YES = '1'.
*        WA_XML-HR_NO = '0'.
*        WA_XML-ELOS = <FS_OPD_ONCOLOGY_PDF>-HOSEST.
*      ELSEIF <FS_OPD_ONCOLOGY_PDF>-HOSREQ = 'NO'.
*        WA_XML-HR_YES = '0'.
*        WA_XML-HR_NO = '1'.
*      ENDIF.
*
*      WA_XML-CURR_DATE = SYS_DATE.
*      WA_XML-CURR_TIME = SYSTIME_LOCAL.
*
*      MOVE-CORRESPONDING IT_ROW1 TO WA_XML-ROW1_FIELD.
*      MOVE-CORRESPONDING IT_ROW2 TO WA_XML-ROW2_FIELD.
*      MOVE-CORRESPONDING IT_ROW3 TO WA_XML-ROW3_FIELD.
*      MOVE-CORRESPONDING IT_ROW4 TO WA_XML-ROW4_FIELD.

      IF <fs_opd_oncology_pdf>-consrec = 'YES'.                   """CONSTITUTIONAL"""
        wa_row1-cory = <fs_opd_oncology_pdf>-consrec.
      ELSE.
        wa_row1-corn = <fs_opd_oncology_pdf>-consrec.
      ENDIF.
      IF <fs_opd_oncology_pdf>-consgen = 'YES'.                   """CONSTITUTIONAL"""
        wa_row1-cogy = <fs_opd_oncology_pdf>-consgen.  " Comment: Transformation uses COGR, not COGY
      ELSE.
        wa_row1-cogn = <fs_opd_oncology_pdf>-consgen.
      ENDIF.
      IF <fs_opd_oncology_pdf>-consobes = 'YES'.                   """CONSTITUTIONAL"""
        wa_row1-cooby = <fs_opd_oncology_pdf>-consobes.
      ELSE.
        wa_row1-coobn = <fs_opd_oncology_pdf>-consobes.
      ENDIF.
      IF <fs_opd_oncology_pdf>-consema = 'YES'.                   """CONSTITUTIONAL"""
        wa_row1-coey = <fs_opd_oncology_pdf>-consema.
      ELSE.
        wa_row1-coen = <fs_opd_oncology_pdf>-consema.
      ENDIF.
      IF <fs_opd_oncology_pdf>-consconv = 'YES'.                   """CONSTITUTIONAL"""
        wa_row1-cocy = <fs_opd_oncology_pdf>-consconv.
      ELSE.
        wa_row1-cocn = <fs_opd_oncology_pdf>-consconv.
      ENDIF.
      IF <fs_opd_oncology_pdf>-consdefo = 'YES'.                   """CONSTITUTIONAL"""
        wa_row1-cody = <fs_opd_oncology_pdf>-consdefo.
      ELSE.
        wa_row1-codn = <fs_opd_oncology_pdf>-consdefo.
      ENDIF.
      wa_row1-coabf = <fs_opd_oncology_pdf>-consab.
      " Append to CONSTITUTIONAL_ITEMS table for transformation
      APPEND wa_row1 TO wa_xml-constitutional_items.

      " Clear for EYES data
      CLEAR: wa_row1.

      IF <fs_opd_oncology_pdf>-eyespink = 'YES'.                   """EYES"""
        wa_row1-epiy = <fs_opd_oncology_pdf>-eyespink.
      ELSE.
        wa_row1-epin = <fs_opd_oncology_pdf>-eyespink.
      ENDIF.
      IF <fs_opd_oncology_pdf>-eyesptos = 'YES'.                   """EYES"""
        wa_row1-epty = <fs_opd_oncology_pdf>-eyesptos.
      ELSE.
        wa_row1-eptn = <fs_opd_oncology_pdf>-eyesptos.
      ENDIF.
      IF <fs_opd_oncology_pdf>-eyesjaun = 'YES'.                   """EYES"""
        wa_row1-ejay = <fs_opd_oncology_pdf>-eyesjaun.
      ELSE.
        wa_row1-ejan = <fs_opd_oncology_pdf>-eyesjaun.
      ENDIF.
      IF <fs_opd_oncology_pdf>-eyesper = 'YES'.                    """EYES"""
        wa_row1-epey = <fs_opd_oncology_pdf>-eyesper.
      ELSE.
        wa_row1-epen = <fs_opd_oncology_pdf>-eyesper.
      ENDIF.
      wa_row1-eyabf = <fs_opd_oncology_pdf>-eyesab.
      wa_row1-eoth = <fs_opd_oncology_pdf>-eyesoth.
      " Append to EYES_ITEMS table for transformation
      APPEND wa_row1 TO wa_xml-eyes_items.

      " Clear for THROAT data
      CLEAR: wa_row2.

      IF <fs_opd_oncology_pdf>-thorlip = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
        wa_row2-thliy = <fs_opd_oncology_pdf>-thorlip.
      ELSE.
        wa_row2-thlin = <fs_opd_oncology_pdf>-thorlip.
      ENDIF.
      IF <fs_opd_oncology_pdf>-thororal = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
        wa_row2-thory = <fs_opd_oncology_pdf>-thororal.
      ELSE.
        wa_row2-thorn = <fs_opd_oncology_pdf>-thororal.
      ENDIF.
      IF <fs_opd_oncology_pdf>-thorsali = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
        wa_row2-thsay = <fs_opd_oncology_pdf>-thorsali.  " Comment: Original code used THORY/THORN - corrected to THSAY/THSAN
      ELSE.
        wa_row2-thsan = <fs_opd_oncology_pdf>-thorsali.
      ENDIF.
      IF <fs_opd_oncology_pdf>-thorphar = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
        wa_row2-thphy = <fs_opd_oncology_pdf>-thorphar.
      ELSE.
        wa_row2-thphn = <fs_opd_oncology_pdf>-thorphar.
      ENDIF.
      IF <fs_opd_oncology_pdf>-thorbleed = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
        wa_row2-thbly = <fs_opd_oncology_pdf>-thorbleed.
      ELSE.
        wa_row2-thbln = <fs_opd_oncology_pdf>-thorbleed.
      ENDIF.
      IF <fs_opd_oncology_pdf>-thorswel = 'YES'.                    """EARS/NOSE/MOUTH/THROAT"""
        wa_row2-thswy = <fs_opd_oncology_pdf>-thorswel.
      ELSE.
        wa_row2-thswn = <fs_opd_oncology_pdf>-thorswel.
      ENDIF.
      wa_row2-thabf = <fs_opd_oncology_pdf>-thorab.
      " Append to THROAT_ITEMS table for transformation
      APPEND wa_row2 TO wa_xml-throat_items.

      " Clear for RESPIRATORY data
      CLEAR: wa_row2.

      IF <fs_opd_oncology_pdf>-respeffort = 'YES'.                    """RESPIRATORY"""
        wa_row2-reefy = <fs_opd_oncology_pdf>-respeffort.
      ELSE.
        wa_row2-reefn = <fs_opd_oncology_pdf>-respeffort.
      ENDIF.
      IF <fs_opd_oncology_pdf>-respausult = 'YES'.                    """RESPIRATORY"""
        wa_row2-reasy = <fs_opd_oncology_pdf>-respausult.
      ELSE.
        wa_row2-reasn = <fs_opd_oncology_pdf>-respausult.
      ENDIF.
      IF <fs_opd_oncology_pdf>-respperc = 'YES'.                    """RESPIRATORY"""
        wa_row2-repey = <fs_opd_oncology_pdf>-respperc.
      ELSE.
        wa_row2-repen = <fs_opd_oncology_pdf>-respperc.
      ENDIF.
      IF <fs_opd_oncology_pdf>-respchest = 'YES'.                    """RESPIRATORY"""
        wa_row2-rechy = <fs_opd_oncology_pdf>-respchest.
      ELSE.
        wa_row2-rechn = <fs_opd_oncology_pdf>-respchest.
      ENDIF.
      wa_row2-reabf = <fs_opd_oncology_pdf>-respab.
      " Append to RESPIRATORY_ITEMS table for transformation
      APPEND wa_row2 TO wa_xml-respiratory_items.

      " Clear for GENITOURINARY data
      CLEAR: wa_row2.

      IF <fs_opd_oncology_pdf>-gentogenit = 'YES'.                    """GENITOURINARY"""
        wa_row2-ggeny = <fs_opd_oncology_pdf>-gentogenit.
      ELSE.
        wa_row2-ggenn = <fs_opd_oncology_pdf>-gentogenit.
      ENDIF.
      IF <fs_opd_oncology_pdf>-genitpros = 'YES'.                    """GENITOURINARY"""
        wa_row2-gepry = <fs_opd_oncology_pdf>-genitpros.
      ELSE.
        wa_row2-geprn = <fs_opd_oncology_pdf>-genitpros.
      ENDIF.
      wa_row2-geabf = <fs_opd_oncology_pdf>-genitab.
      " Append to GENITOURINARY_ITEMS table for transformation
      APPEND wa_row2 TO wa_xml-genitourinary_items.

      " Clear for NECK data
      CLEAR: wa_row3.

      IF <fs_opd_oncology_pdf>-necktend = 'YES'.                    """NECK"""
        wa_row3-ntey = <fs_opd_oncology_pdf>-necktend.
      ELSE.
        wa_row3-nten = <fs_opd_oncology_pdf>-necktend.
      ENDIF.
      IF <fs_opd_oncology_pdf>-neckmass = 'YES'.                    """NECK"""
        wa_row3-nmay = <fs_opd_oncology_pdf>-neckmass.
      ELSE.
        wa_row3-nman = <fs_opd_oncology_pdf>-neckmass.
      ENDIF.
      IF <fs_opd_oncology_pdf>-necktrach = 'YES'.                   """NECK"""
        wa_row3-ntry = <fs_opd_oncology_pdf>-necktrach.
      ELSE.
        wa_row3-ntrn = <fs_opd_oncology_pdf>-necktrach.
      ENDIF.
      IF <fs_opd_oncology_pdf>-neckthyro = 'YES'.                   """NECK"""
        wa_row3-nthy = <fs_opd_oncology_pdf>-neckthyro.
      ELSE.
        wa_row3-nthn = <fs_opd_oncology_pdf>-neckthyro.
      ENDIF.
      IF <fs_opd_oncology_pdf>-necknodules = 'YES'.                  """NECK"""
        wa_row3-nnoy = <fs_opd_oncology_pdf>-necknodules.
      ELSE.
        wa_row3-nnon = <fs_opd_oncology_pdf>-necknodules.
      ENDIF.
      IF <fs_opd_oncology_pdf>-necktenderness = 'YES'.               """NECK"""
        wa_row3-nnesy = <fs_opd_oncology_pdf>-necktenderness.  " Comment: Transformation uses NNEY, not NNESY
      ELSE.
        wa_row3-nnesn = <fs_opd_oncology_pdf>-necktenderness.  " Comment: Transformation uses NNEN, not NNESN
      ENDIF.
      IF <fs_opd_oncology_pdf>-neckmov = 'YES'.                      """NECK"""
        wa_row3-nmoy = <fs_opd_oncology_pdf>-neckmov.
      ELSE.
        wa_row3-nmon = <fs_opd_oncology_pdf>-neckmov.
      ENDIF.
      IF <fs_opd_oncology_pdf>-neckbruits = 'YES'.                   """NECK"""
        wa_row3-nbry = <fs_opd_oncology_pdf>-neckbruits.
      ELSE.
        wa_row3-nbrn = <fs_opd_oncology_pdf>-neckbruits.
      ENDIF.
      wa_row3-nabf = <fs_opd_oncology_pdf>-neckab.
      " Append to NECK_ITEMS table for transformation
      APPEND wa_row3 TO wa_xml-neck_items.

      " Clear for PSYCHIATRIC data
      CLEAR: wa_row3.

      IF <fs_opd_oncology_pdf>-psycorien = 'YES'.                   """PSYCHIATRIC"""
        wa_row3-pory = <fs_opd_oncology_pdf>-psycorien.
      ELSE.
        wa_row3-porn = <fs_opd_oncology_pdf>-psycorien.
      ENDIF.
      IF <fs_opd_oncology_pdf>-psycappro = 'YES'.                   """PSYCHIATRIC"""
        wa_row3-papy = <fs_opd_oncology_pdf>-psycappro.
      ELSE.
        wa_row3-papn = <fs_opd_oncology_pdf>-psycappro.
      ENDIF.
      IF <fs_opd_oncology_pdf>-psycintact = 'YES'.                   """PSYCHIATRIC"""
        wa_row3-piny = <fs_opd_oncology_pdf>-psycintact.
      ELSE.
        wa_row3-pinn = <fs_opd_oncology_pdf>-psycintact.
      ENDIF.
      wa_row3-pabf = <fs_opd_oncology_pdf>-psycab.
      " Append to PSYCHIATRIC_ITEMS table for transformation
      APPEND wa_row3 TO wa_xml-psychiatric_items.

      " Clear for CARDIOVASCULAR data
      CLEAR: wa_row3.

      IF <fs_opd_oncology_pdf>-cardpedal = 'YES'.                   """CARDIOVASCULAR"""
        wa_row3-capey = <fs_opd_oncology_pdf>-cardpedal.
      ELSE.
        wa_row3-capen = <fs_opd_oncology_pdf>-cardpedal.
      ENDIF.
      IF <fs_opd_oncology_pdf>-cardcarot = 'YES'.                   """CARDIOVASCULAR"""
        wa_row3-cacay = <fs_opd_oncology_pdf>-cardcarot.
      ELSE.
        wa_row3-cacan = <fs_opd_oncology_pdf>-cardcarot.
      ENDIF.
      IF <fs_opd_oncology_pdf>-cardperi = 'YES'.                   """CARDIOVASCULAR"""
        wa_row3-capary = <fs_opd_oncology_pdf>-cardperi.
      ELSE.
        wa_row3-caparn = <fs_opd_oncology_pdf>-cardperi.
      ENDIF.
      wa_row3-caabf = <fs_opd_oncology_pdf>-cardab.
      " Append to CARDIOVASCULAR_ITEMS table for transformation
      APPEND wa_row3 TO wa_xml-cardiovascular_items.

      " Clear for MUSCULOSKELETAL data
      CLEAR: wa_row3.

      IF <fs_opd_oncology_pdf>-muscabnorg = 'YES'.                   """MUSCULOSKELETAL"""
        wa_row3-maby = <fs_opd_oncology_pdf>-muscabnorg.
      ELSE.
        wa_row3-mabn = <fs_opd_oncology_pdf>-muscabnorg.
      ENDIF.
      IF <fs_opd_oncology_pdf>-muscdigital = 'YES'.                   """MUSCULOSKELETAL"""
        wa_row3-mdiy = <fs_opd_oncology_pdf>-muscdigital.
      ELSE.
        wa_row3-mdin = <fs_opd_oncology_pdf>-muscdigital.
      ENDIF.
      IF <fs_opd_oncology_pdf>-muscwast = 'YES'.                   """MUSCULOSKELETAL"""
        wa_row3-mway = <fs_opd_oncology_pdf>-muscwast.
      ELSE.
        wa_row3-mwan = <fs_opd_oncology_pdf>-muscwast.
      ENDIF.
      IF <fs_opd_oncology_pdf>-muscdefo = 'YES'.                   """MUSCULOSKELETAL"""
        wa_row3-mdey = <fs_opd_oncology_pdf>-muscdefo.
      ELSE.
        wa_row3-mden = <fs_opd_oncology_pdf>-muscdefo.
      ENDIF.
      IF <fs_opd_oncology_pdf>-musclimit = 'YES'.                   """MUSCULOSKELETAL"""
        wa_row3-mliy = <fs_opd_oncology_pdf>-musclimit.
      ELSE.
        wa_row3-mlin = <fs_opd_oncology_pdf>-musclimit.
      ENDIF.
      wa_row3-mabf = <fs_opd_oncology_pdf>-muscab.
      " Append to MUSCULOSKELETAL_ITEMS table for transformation
      APPEND wa_row3 TO wa_xml-musculoskeletal_items.

      " Clear for NEUROLOGIC data
      CLEAR: wa_row3.

      IF <fs_opd_oncology_pdf>-neurcons = 'YES'.                       """NEUROLOGIC"""
        wa_row3-nucoy = <fs_opd_oncology_pdf>-neurcons.
      ELSE.
        wa_row3-nucon = <fs_opd_oncology_pdf>-neurcons.
      ENDIF.
      IF <fs_opd_oncology_pdf>-neurabnorgas = 'YES'.                   """NEUROLOGIC"""
        wa_row3-nuaby = <fs_opd_oncology_pdf>-neurabnorgas.
      ELSE.
        wa_row3-nuabn = <fs_opd_oncology_pdf>-neurabnorgas.
      ENDIF.
      wa_row3-nuabf = <fs_opd_oncology_pdf>-neurab.
      " Append to NEUROLOGIC_ITEMS table for transformation
      APPEND wa_row3 TO wa_xml-neurologic_items.

      " Clear for ABDOMEN data
      CLEAR: wa_row4.

      IF <fs_opd_oncology_pdf>-abdodist = 'YES'.                   """ABDOMEN1"""
        wa_row4-adiy = <fs_opd_oncology_pdf>-abdodist.
      ELSE.
        wa_row4-adin = <fs_opd_oncology_pdf>-abdodist.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdosoft = 'YES'.                   """ABDOMEN2"""
        wa_row4-asoy = <fs_opd_oncology_pdf>-abdosoft.
      ELSE.
        wa_row4-ason = <fs_opd_oncology_pdf>-abdosoft.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdomass = 'YES'.                   """ABDOMEN3"""
        wa_row4-amay = <fs_opd_oncology_pdf>-abdomass.
      ELSE.
        wa_row4-aman = <fs_opd_oncology_pdf>-abdomass.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdotend = 'YES'.                   """ABDOMEN4"""
        wa_row4-atey = <fs_opd_oncology_pdf>-abdotend.
      ELSE.
        wa_row4-aten = <fs_opd_oncology_pdf>-abdotend.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdobowel = 'YES'.                   """ABDOMEN5"""
        wa_row4-aboy = <fs_opd_oncology_pdf>-abdobowel.
      ELSE.
        wa_row4-abon = <fs_opd_oncology_pdf>-abdobowel.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdoorgan = 'YES'.                   """ABDOMEN6"""
        wa_row4-aory = <fs_opd_oncology_pdf>-abdoorgan.
      ELSE.
        wa_row4-aorn = <fs_opd_oncology_pdf>-abdoorgan.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdohern = 'YES'.                   """ABDOMEN7"""
        wa_row4-ahey = <fs_opd_oncology_pdf>-abdohern.
      ELSE.
        wa_row4-ahen = <fs_opd_oncology_pdf>-abdohern.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdopr = 'YES'.                   """ABDOMEN8"""
        wa_row4-apry = <fs_opd_oncology_pdf>-abdopr.
      ELSE.
        wa_row4-aprn = <fs_opd_oncology_pdf>-abdopr.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdohaem = 'YES'.                   """ABDOMEN9"""
        wa_row4-ahay = <fs_opd_oncology_pdf>-abdohaem.
      ELSE.
        wa_row4-ahan = <fs_opd_oncology_pdf>-abdohaem.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdospasm = 'YES'.                   """ABDOMEN10"""
        wa_row4-aspy = <fs_opd_oncology_pdf>-abdospasm.
      ELSE.
        wa_row4-aspn = <fs_opd_oncology_pdf>-abdospasm.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdofissu = 'YES'.                   """ABDOMEN11"""
        wa_row4-afissy = <fs_opd_oncology_pdf>-abdofissu.  " Comment: Transformation uses AFIY, not AFISSY
      ELSE.
        wa_row4-afissn = <fs_opd_oncology_pdf>-abdofissu.  " Comment: Transformation uses AFIN, not AFISSN
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdofist = 'YES'.                   """ABDOMEN12"""
        wa_row4-afisty = <fs_opd_oncology_pdf>-abdofist.   " Comment: Transformation uses AFIY, not AFISTY (same field as AFISSU)
      ELSE.
        wa_row4-afistn = <fs_opd_oncology_pdf>-abdofist.   " Comment: Transformation uses AFIN, not AFISTN (same field as AFISSU)
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdogrow = 'YES'.                   """ABDOMEN13"""
        wa_row4-agry = <fs_opd_oncology_pdf>-abdogrow.
      ELSE.
        wa_row4-agrn = <fs_opd_oncology_pdf>-abdogrow.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdoprtender = 'YES'.                   """ABDOMEN14"""
        wa_row4-atney = <fs_opd_oncology_pdf>-abdoprtender.  " Comment: Transformation uses ATNY, not ATNEY
      ELSE.
        wa_row4-atnen = <fs_opd_oncology_pdf>-abdoprtender.  " Comment: Transformation uses ATNN, not ATNEN
      ENDIF.
      IF <fs_opd_oncology_pdf>-andoblood = 'YES'.                   """ABDOMEN15"""
        wa_row4-ably = <fs_opd_oncology_pdf>-andoblood.
      ELSE.
        wa_row4-abln = <fs_opd_oncology_pdf>-andoblood.
      ENDIF.
      IF <fs_opd_oncology_pdf>-abdomucous = 'YES'.                   """ABDOMEN16"""
        wa_row4-amuy = <fs_opd_oncology_pdf>-abdomucous.
      ELSE.
        wa_row4-amun = <fs_opd_oncology_pdf>-abdomucous.
      ENDIF.
      wa_row4-aabf = <fs_opd_oncology_pdf>-abdoab.                  """ABDOMEN17"""
      " Append to ABDOMEN_ITEMS table for transformation
      APPEND wa_row4 TO wa_xml-abdomen_items.

      " Clear for LYMPHATIC data
      CLEAR: wa_row4.

      IF <fs_opd_oncology_pdf>-lympneck = 'YES'.                   """LYMPHATIC"""
        wa_row4-lney = <fs_opd_oncology_pdf>-lympneck.
      ELSE.
        wa_row4-lnen = <fs_opd_oncology_pdf>-lympneck.
      ENDIF.
      IF <fs_opd_oncology_pdf>-lympaxill = 'YES'.                   """LYMPHATIC"""
        wa_row4-lxiy = <fs_opd_oncology_pdf>-lympaxill.
      ELSE.
        wa_row4-lxin = <fs_opd_oncology_pdf>-lympaxill.
      ENDIF.
      IF <fs_opd_oncology_pdf>-lympgroin = 'YES'.                   """LYMPHATIC"""
        wa_row4-lgry = <fs_opd_oncology_pdf>-lympgroin.
      ELSE.
        wa_row4-lgrn = <fs_opd_oncology_pdf>-lympgroin.
      ENDIF.
*      WA_ROW4-LABF = <FS_OPD_ONCOLOGY_PDF>-LYMPAB.          """ MISMATCHED!! Lympab = Other, Lympoth = Ab Finding
*      WA_ROW4-LYOTH = <FS_OPD_ONCOLOGY_PDF>-LYMPOTH.        """ In form & XML: lyoth = Other, labf = Ab Finding
      wa_row4-labf = <fs_opd_oncology_pdf>-lympoth.          " Replaced here. No mismatch now.
      wa_row4-lyoth = <fs_opd_oncology_pdf>-lympab.
      " Append to LYMPHATIC_ITEMS table for transformation
      APPEND wa_row4 TO wa_xml-lymphatic_items.

      " Clear for SKIN data
      CLEAR: wa_row4.

      IF <fs_opd_oncology_pdf>-skininsp = 'YES'.                   """SKIN"""
        wa_row4-siny = <fs_opd_oncology_pdf>-skininsp.
      ELSE.
        wa_row4-sinn = <fs_opd_oncology_pdf>-skininsp.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinulcers = 'YES'.                   """SKIN"""
        wa_row4-suly = <fs_opd_oncology_pdf>-skinulcers.
      ELSE.
        wa_row4-suln = <fs_opd_oncology_pdf>-skinulcers.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinswel = 'YES'.                   """SKIN"""
        wa_row4-sswy = <fs_opd_oncology_pdf>-skinswel.
      ELSE.
        wa_row4-sswn = <fs_opd_oncology_pdf>-skinswel.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinnail = 'YES'.                   """SKIN"""
        wa_row4-snay = <fs_opd_oncology_pdf>-skinnail.
      ELSE.
        wa_row4-snan = <fs_opd_oncology_pdf>-skinnail.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinvari = 'YES'.                   """SKIN"""
        wa_row4-svay = <fs_opd_oncology_pdf>-skinvari.
      ELSE.
        wa_row4-svan = <fs_opd_oncology_pdf>-skinvari.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinwound = 'YES'.                   """SKIN"""
        wa_row4-swoy = <fs_opd_oncology_pdf>-skinwound.
      ELSE.
        wa_row4-swon = <fs_opd_oncology_pdf>-skinwound.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinpalpa = 'YES'.                   """SKIN"""
        wa_row4-ssky = <fs_opd_oncology_pdf>-skinpalpa.
      ELSE.
        wa_row4-sskn = <fs_opd_oncology_pdf>-skinpalpa.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinindur = 'YES'.                   """SKIN"""
        wa_row4-sindy = <fs_opd_oncology_pdf>-skinindur.
      ELSE.
        wa_row4-sindn = <fs_opd_oncology_pdf>-skinindur.
      ENDIF.
      IF <fs_opd_oncology_pdf>-skinsubc = 'YES'.                   """SKIN"""
        wa_row4-ssuy = <fs_opd_oncology_pdf>-skinsubc.
      ELSE.
        wa_row4-ssun = <fs_opd_oncology_pdf>-skinsubc.
      ENDIF.
      wa_row4-sabf = <fs_opd_oncology_pdf>-skinab.
      " Append to SKIN_ITEMS table for transformation
      APPEND wa_row4 TO wa_xml-skin_items.

      " Clear for BREAST data
      CLEAR: wa_row4.

      IF <fs_opd_oncology_pdf>-breasinsp = 'YES'.                   """BREAST"""
        wa_row4-biny = <fs_opd_oncology_pdf>-breasinsp.
      ELSE.
        wa_row4-binn = <fs_opd_oncology_pdf>-breasinsp.
      ENDIF.
      IF <fs_opd_oncology_pdf>-breassymm = 'YES'.                   """BREAST"""
        wa_row4-bsyy = <fs_opd_oncology_pdf>-breassymm.
      ELSE.
        wa_row4-bsyn = <fs_opd_oncology_pdf>-breassymm.
      ENDIF.
      IF <fs_opd_oncology_pdf>-breasskin = 'YES'.                   """BREAST"""
        wa_row4-bsky = <fs_opd_oncology_pdf>-breasskin.
      ELSE.
        wa_row4-bskn = <fs_opd_oncology_pdf>-breasskin.
      ENDIF.
      IF <fs_opd_oncology_pdf>-breasnipple = 'YES'.                   """BREAST"""
        wa_row4-bniy = <fs_opd_oncology_pdf>-breasnipple.
      ELSE.
        wa_row4-bnin = <fs_opd_oncology_pdf>-breasnipple.
      ENDIF.
      IF <fs_opd_oncology_pdf>-breaspalp = 'YES'.                   """BREAST"""
        wa_row4-bpay = <fs_opd_oncology_pdf>-breaspalp.
      ELSE.
        wa_row4-bpan = <fs_opd_oncology_pdf>-breaspalp.
      ENDIF.
      IF <fs_opd_oncology_pdf>-breaslump = 'YES'.                   """BREAST"""
        wa_row4-bbry = <fs_opd_oncology_pdf>-breaslump.
      ELSE.
        wa_row4-bbrn = <fs_opd_oncology_pdf>-breaslump.
      ENDIF.
      IF <fs_opd_oncology_pdf>-breastender = 'YES'.                   """BREAST"""
        wa_row4-btey = <fs_opd_oncology_pdf>-breastender.
      ELSE.
        wa_row4-bten = <fs_opd_oncology_pdf>-breastender.
      ENDIF.
      wa_row4-babf = <fs_opd_oncology_pdf>-breasab.
      " Append to BREAST_ITEMS table for transformation
      APPEND wa_row4 TO wa_xml-breast_items.

      " Clear work areas after use - these are no longer needed as we populate directly into WA_XML tables
      " The original APPEND logic has been replaced by direct population into the transformation tables
      " APPEND WA_ROW1 TO IT_ROW1.
      " CLEAR: WA_ROW1.
      " APPEND WA_ROW2 TO IT_ROW2.
      " CLEAR: WA_ROW2.
      " APPEND WA_ROW3 TO IT_ROW3.
      " CLEAR: WA_ROW3.
      " APPEND WA_ROW4 TO IT_ROW4.
      " CLEAR: WA_ROW4.

      " Populate main XML structure fields
      wa_xml-pdfd          = <fs_opd_oncology_pdf>-provdia.
      wa_xml-inv_plan      = <fs_opd_oncology_pdf>-invstpl.
      wa_xml-medi_adv      = <fs_opd_oncology_pdf>-maintreat.

      IF <fs_opd_oncology_pdf>-hosreq = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-elos = <fs_opd_oncology_pdf>-hosest.
      ELSEIF <fs_opd_oncology_pdf>-hosreq = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-allergy = <fs_opd_oncology_pdf>-allergy.
      wa_xml-follow_date = <fs_opd_oncology_pdf>-followdate.
      wa_xml-remarks = <fs_opd_oncology_pdf>-remarks.

*      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_opd_oncology_pdf>-doctorid
*      INTO @DATA(doc_details).
*
*      wa_xml-doc_degree  = doc_details-doctordegree.
*      wa_xml-doc_reg  = doc_details-doctorreg.
*      wa_xml-docname2 = ls_clinic-docname.
*
*      SELECT SINGLE attachment FROM zdoctor_sign
*      WHERE doctoruserid = @<fs_opd_oncology_pdf>-zcreatedby
*      INTO @wa_xml-signature.

      DATA docid TYPE zdoc_visit_id.
      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_opd_oncology_pdf>-zcreatedby INTO @DATA(doc_detils).
      docid = doc_detils-doctorid.
      DATA(lv_doc_id) = |{ docid ALPHA = IN }|.
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @lv_doc_id
      INTO @DATA(ls_doctor).
      wa_xml-doc_degree = ls_doctor-doctordegree.
      wa_xml-doc_reg  = ls_doctor-doctorreg.
      wa_xml-docname2 = ls_doctor-doctorname.



      wa_xml-curr_date = sys_date.
      wa_xml-curr_time = systime_local.

      SORT : it_med_pdf BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_med_pdf ASSIGNING FIELD-SYMBOL(<fs_med_pdf>).
        CONCATENATE <fs_med_pdf>-medcinname '(' <fs_med_pdf>-productstatus ')' INTO wa_med_item-med_name SEPARATED BY space.
        wa_med_item-med_when  =       <fs_med_pdf>-zwhen .
        wa_med_item-med_route =      <fs_med_pdf>-route.
        wa_med_item-med_valu  =       <fs_med_pdf>-value .
        wa_med_item-med_dur   =       <fs_med_pdf>-duration .
        wa_med_item-med_fre   =       <fs_med_pdf>-dosage .
        IF <fs_med_pdf>-note IS NOT INITIAL.
          IF note_flag = 1.
            wa_note_item-notetxt = 'NOTE :'.
            note_flag += 1.
          ENDIF.
          CONCATENATE <fs_med_pdf>-medcinname ':' <fs_med_pdf>-note INTO wa_note_item-notevalue SEPARATED BY space.
          APPEND wa_note_item TO it_note_items.
          CLEAR:  wa_note_item.
        ENDIF.

        APPEND wa_med_item TO it_med_items.
        CLEAR : wa_med_item .
      ENDLOOP.

      MOVE-CORRESPONDING it_med_items TO wa_xml-med_items.
      MOVE-CORRESPONDING it_note_items TO wa_xml-note.

      " The MOVE-CORRESPONDING statements are no longer needed as we populate directly into the transformation tables
      " MOVE-CORRESPONDING IT_ROW1 TO WA_XML-ROW1_FIELD.
      " MOVE-CORRESPONDING IT_ROW2 TO WA_XML-ROW2_FIELD.
      " MOVE-CORRESPONDING IT_ROW3 TO WA_XML-ROW3_FIELD.
      " MOVE-CORRESPONDING IT_ROW4 TO WA_XML-ROW4_FIELD.

      " Note: You may need to populate additional fields like:
      " WA_XML-ALLERGY = <FS_OPD_ONCOLOGY_PDF>-ALLERGY_FIELD.     " Field mapping needed
      " WA_XML-FOLLOW_DATE = <FS_OPD_ONCOLOGY_PDF>-FOLLOW_FIELD.  " Field mapping needed
      " WA_XML-REMARKS = <FS_OPD_ONCOLOGY_PDF>-REMARKS_FIELD.     " Field mapping needed
      " WA_XML-DOCNAME2 = <FS_OPD_ONCOLOGY_PDF>-DOCNAME2_FIELD.   " Field mapping needed
      " WA_XML-DOC_DEGREE = <FS_OPD_ONCOLOGY_PDF>-DOC_DEGREE_FIELD. " Field mapping needed
      " WA_XML-DOC_REG = <FS_OPD_ONCOLOGY_PDF>-DOC_REG_FIELD.     " Field mapping needed

      " ===============================================================================
      " FIELD NAME MISMATCHES IDENTIFIED:
      " ===============================================================================
      " 1. WA_ROW1-COGY should be COGR in transformation
      " 2. WA_ROW3-NNESY should be NNEY in transformation
      " 3. WA_ROW3-NNESN should be NNEN in transformation
      " 4. WA_ROW4-AFISSY should be AFIY in transformation
      " 5. WA_ROW4-AFISSN should be AFIN in transformation
      " 6. WA_ROW4-AFISTY should be AFIY in transformation (same as AFISSU)
      " 7. WA_ROW4-AFISTN should be AFIN in transformation (same as AFISSU)
      " 8. WA_ROW4-ATNEY should be ATNY in transformation
      " 9. WA_ROW4-ATNEN should be ATNN in transformation
      " 10. SYS_DATE should be SY_DATE
      " 11. SYSTIME_LOCAL should be SY_UZEIT
      " ===============================================================================


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_oncology_trans SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) =
            cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          "adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres) = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


          DATA(cookies_pres) = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) =  http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                ).
          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                           i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
          ENDLOOP.
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.
**********************************************************************
*                           Call Adobe Form
**********************************************************************

* Start Changes by Ishani Jana

      " Prepare form name based on location
      DATA(lv_form_name) = COND string( WHEN ls_patreg-zloc_detl = 'KOLKATA'
                                         THEN 'ZOPD_PRES_ONCOLOGY_V2'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_ONCOLOGY' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRES_ONCOLOGY_V2' ).

          CLEAR lv_endpoint1.

          "create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          "adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate(
            json        = lv_response2_pres
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_pres IS BOUND.
            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
              CHANGING
                cr_abap_data  = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.


      TRY.

          DATA(lv_endpoint2) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.   " Added by Ishani Jana

          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
           cl_http_destination_provider=>create_by_url( lv_endpoint2 ).                        " Added by Ishani Jana
*    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRES_ONCOLOGY_V2/templates/ZOPD_PRES_ONCOLOGY_V2' ).
          CLEAR lv_endpoint2.

          "create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          "adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.
      lr_data4 = /ui2/cl_json=>generate(
        json        = lv_response3_pres
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data  = rs_template
        ).
      ENDIF.
**********************************************************************
      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
*             ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_opd_oncology_pdf>-attachment = lv_pdf.
      <fs_opd_oncology_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_opd_oncology_pdf>-opdbill '.PDF' INTO <fs_opd_oncology_pdf>-filename.

      MODIFY ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
      ENTITY zhims_i_zopd_oncology
      UPDATE FIELDS ( attachment mimetype filename )
      WITH CORRESPONDING #( it_oncology )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

    ENDLOOP.
  ENDMETHOD.
  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_cba_med.

    SELECT opdbill, slno, zuid FROM zonco_medc_dt
        FOR ALL ENTRIES IN @entities
        WHERE opdbill = @entities-opdbill
        AND zuid = @entities-zuuid
         INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_m TYPE zopd_doc_ser-slno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key).
      SELECT MAX( slno ) FROM zoncology_medc
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        IF lt_tab IS NOT INITIAL .   "Data"
          ls_item-slno = lv_itemno.

        ELSE.
          lv_m = lv_m + 1.
          ls_item-slno = lv_m.
        ENDIF.
        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_zopd_oncology_medc.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ONCOLOGY'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

    IF  requested_authorizations-%update = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

*        IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
*      IF ls_auth-readflag = abap_true.
*        result-%action-Edit =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%action-Edit =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.


    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

    IF requested_authorizations-%action-oncology_print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-oncology_print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-oncology_print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."

  ENDMETHOD.

  METHOD fetchpreviousdata.




    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
    ENTITY zhims_i_zopd_oncology
    ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-fetchm = 'Yes'.

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zopd_oncology
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
        ENTITY zhims_i_zopd_oncology BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zoncology_medc
        WHERE opd_bill = @ls_card-opdbill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
           ENTITY zhims_i_zopd_oncology
           UPDATE FIELDS (

      chiefcomp
      histprill
      painscrn
      painscore
      painmanage
      pamedhist
      famiyhist
      socialhist
      currmed
      phybp
      phytemp
      phyres
      phypulse
      phyreh
      phychar
      genappear
      consrec
      consgen
      consobes
      consema
      consconv
      consdefo
      consab
      eyespink
      eyesptos
      eyesjaun
      eyesper
      eyesoth
      eyesab
      thorlip
      thororal
      thorsali
      thorphar
      thorbleed
      thorswel
      thorab
      respeffort
      respausult
      respperc
      respchest
      respab
      gentogenit
      genitpros
      genitab
      necktend
      neckmass
      necktrach
      neckthyro
      necknodules
      necktenderness
      neckmov
      neckbruits
      neckab
      abdodist
      abdosoft
      abdomass
      abdotend
      abdobowel
      abdoorgan
      abdohern
      abdopr
      abdohaem
      abdospasm
      abdofissu
      abdofist
      abdogrow
      abdoprtender
      andoblood
      abdomucous
      abdoab
      lympneck
      lympaxill
      lympgroin
      lympab
      lympoth
      cardpedal
      cardcarot
      cardperi
      cardab
      neurcons
      neurabnorgas
      neurab
      muscabnorg
      muscdigital
      muscwast
      muscdefo
      musclimit
      muscab
      skininsp
      skinulcers
      skinswel
      skinnail
      skinvari
      skinwound
      skinpalpa
      skinindur
      skinsubc
      skinab
      psycorien
      psycappro
      psycintact
      psycab
      breasinsp
      breassymm
      breasskin
      breasnipple
      breaspalp
      breaslump
      breastender
      breasab
      provdia
      invstpl
      maintreat
      hosreq
      hosest
      zdate
      ztime
      followdate

            )

           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

      chiefcomp     = ls_card-chiefcomp
      histprill     = ls_card-histprill
      painscrn      = ls_card-painscrn
      painscore     = ls_card-painscore
      painmanage    = ls_card-painmanage
      pamedhist     = ls_card-pamedhist
      famiyhist     = ls_card-famiyhist
      socialhist    = ls_card-socialhist
      currmed       = ls_card-currmed
      phybp         = ls_card-phybp
      phytemp       = ls_card-phytemp
      phyres        = ls_card-phyres
      phypulse      = ls_card-phypulse
      phyreh        = ls_card-phyreh
      phychar       = ls_card-phychar
      genappear     = ls_card-genappear
      consrec       = ls_card-consrec
      consgen       = ls_card-consgen
      consobes      = ls_card-consobes
      consema       = ls_card-consema
      consconv      = ls_card-consconv
      consdefo      = ls_card-consdefo
      consab        = ls_card-consab
      eyespink      = ls_card-eyespink
      eyesptos      = ls_card-eyesptos
      eyesjaun      = ls_card-eyesjaun
      eyesper       = ls_card-eyesper
      eyesoth       = ls_card-eyesoth
      eyesab        = ls_card-eyesab
      thorlip       = ls_card-thorlip
      thororal      = ls_card-thororal
      thorsali      = ls_card-thorsali
      thorphar      = ls_card-thorphar
      thorbleed     = ls_card-thorbleed
      thorswel      = ls_card-thorswel
      thorab        = ls_card-thorab
      respeffort    = ls_card-respeffort
      respausult    = ls_card-respausult
      respperc      = ls_card-respperc
      respchest     = ls_card-respchest
      respab        = ls_card-respab
      gentogenit    = ls_card-gentogenit
      genitpros     = ls_card-genitpros
      genitab       = ls_card-genitab
      necktend      = ls_card-necktend
      neckmass      = ls_card-neckmass
      necktrach     = ls_card-necktrach
      neckthyro     = ls_card-neckthyro
      necknodules   = ls_card-necknodules
      necktenderness = ls_card-necktenderness
      neckmov       = ls_card-neckmov
      neckbruits    = ls_card-neckbruits
      neckab        = ls_card-neckab
      abdodist      = ls_card-abdodist
      abdosoft      = ls_card-abdosoft
      abdomass      = ls_card-abdomass
      abdotend      = ls_card-abdotend
      abdobowel     = ls_card-abdobowel
      abdoorgan     = ls_card-abdoorgan
      abdohern      = ls_card-abdohern
      abdopr        = ls_card-abdopr
      abdohaem      = ls_card-abdohaem
      abdospasm     = ls_card-abdospasm
      abdofissu     = ls_card-abdofissu
      abdofist      = ls_card-abdofist
      abdogrow      = ls_card-abdogrow
      abdoprtender  = ls_card-abdoprtender
      andoblood     = ls_card-andoblood
      abdomucous    = ls_card-abdomucous
      abdoab        = ls_card-abdoab
      lympneck      = ls_card-lympneck
      lympaxill     = ls_card-lympaxill
      lympgroin     = ls_card-lympgroin
      lympab        = ls_card-lympab
      lympoth       = ls_card-lympoth
      cardpedal     = ls_card-cardpedal
      cardcarot     = ls_card-cardcarot
      cardperi      = ls_card-cardperi
      cardab        = ls_card-cardab
      neurcons      = ls_card-neurcons
      neurabnorgas  = ls_card-neurabnorgas
      neurab        = ls_card-neurab
      muscabnorg    = ls_card-muscabnorg
      muscdigital   = ls_card-muscdigital
      muscwast      = ls_card-muscwast
      muscdefo      = ls_card-muscdefo
      musclimit     = ls_card-musclimit
      muscab        = ls_card-muscab
      skininsp      = ls_card-skininsp
      skinulcers    = ls_card-skinulcers
      skinswel      = ls_card-skinswel
      skinnail      = ls_card-skinnail
      skinvari      = ls_card-skinvari
      skinwound     = ls_card-skinwound
      skinpalpa     = ls_card-skinpalpa
      skinindur     = ls_card-skinindur
      skinsubc      = ls_card-skinsubc
      skinab        = ls_card-skinab
      psycorien     = ls_card-psycorien
      psycappro     = ls_card-psycappro
      psycintact    = ls_card-psycintact
      psycab        = ls_card-psycab
      breasinsp     = ls_card-breasinsp
      breassymm     = ls_card-breassymm
      breasskin     = ls_card-breasskin
      breasnipple   = ls_card-breasnipple
      breaspalp     = ls_card-breaspalp
      breaslump     = ls_card-breaslump
      breastender   = ls_card-breastender
      breasab       = ls_card-breasab
      provdia       = ls_card-provdia
      invstpl       = ls_card-invstpl
      maintreat     = ls_card-maintreat
      hosreq        = ls_card-hosreq
      hosest        = ls_card-hosest
      zdate         = ls_card-zdate
      ztime         = ls_card-ztime
      followdate    = ls_card-followdate

                       %control  = VALUE #(

      chiefcomp       = if_abap_behv=>mk-on
      histprill       = if_abap_behv=>mk-on
      painscrn        = if_abap_behv=>mk-on
      painscore       = if_abap_behv=>mk-on
      painmanage      = if_abap_behv=>mk-on
      pamedhist       = if_abap_behv=>mk-on
      famiyhist       = if_abap_behv=>mk-on
      socialhist      = if_abap_behv=>mk-on
      currmed         = if_abap_behv=>mk-on
      phybp           = if_abap_behv=>mk-on
      phytemp         = if_abap_behv=>mk-on
      phyres          = if_abap_behv=>mk-on
      phypulse        = if_abap_behv=>mk-on
      phyreh          = if_abap_behv=>mk-on
      phychar         = if_abap_behv=>mk-on
      genappear       = if_abap_behv=>mk-on
      consrec         = if_abap_behv=>mk-on
      consgen         = if_abap_behv=>mk-on
      consobes        = if_abap_behv=>mk-on
      consema         = if_abap_behv=>mk-on
      consconv        = if_abap_behv=>mk-on
      consdefo        = if_abap_behv=>mk-on
      consab          = if_abap_behv=>mk-on
      eyespink        = if_abap_behv=>mk-on
      eyesptos        = if_abap_behv=>mk-on
      eyesjaun        = if_abap_behv=>mk-on
      eyesper         = if_abap_behv=>mk-on
      eyesoth         = if_abap_behv=>mk-on
      eyesab          = if_abap_behv=>mk-on
      thorlip         = if_abap_behv=>mk-on
      thororal        = if_abap_behv=>mk-on
      thorsali        = if_abap_behv=>mk-on
      thorphar        = if_abap_behv=>mk-on
      thorbleed       = if_abap_behv=>mk-on
      thorswel        = if_abap_behv=>mk-on
      thorab          = if_abap_behv=>mk-on
      respeffort      = if_abap_behv=>mk-on
      respausult      = if_abap_behv=>mk-on
      respperc        = if_abap_behv=>mk-on
      respchest       = if_abap_behv=>mk-on
      respab          = if_abap_behv=>mk-on
      gentogenit      = if_abap_behv=>mk-on
      genitpros       = if_abap_behv=>mk-on
      genitab         = if_abap_behv=>mk-on
      necktend        = if_abap_behv=>mk-on
      neckmass        = if_abap_behv=>mk-on
      necktrach       = if_abap_behv=>mk-on
      neckthyro       = if_abap_behv=>mk-on
      necknodules     = if_abap_behv=>mk-on
      necktenderness  = if_abap_behv=>mk-on
      neckmov         = if_abap_behv=>mk-on
      neckbruits      = if_abap_behv=>mk-on
      neckab          = if_abap_behv=>mk-on
      abdodist        = if_abap_behv=>mk-on
      abdosoft        = if_abap_behv=>mk-on
      abdomass        = if_abap_behv=>mk-on
      abdotend        = if_abap_behv=>mk-on
      abdobowel       = if_abap_behv=>mk-on
      abdoorgan       = if_abap_behv=>mk-on
      abdohern        = if_abap_behv=>mk-on
      abdopr          = if_abap_behv=>mk-on
      abdohaem        = if_abap_behv=>mk-on
      abdospasm       = if_abap_behv=>mk-on
      abdofissu       = if_abap_behv=>mk-on
      abdofist        = if_abap_behv=>mk-on
      abdogrow        = if_abap_behv=>mk-on
      abdoprtender    = if_abap_behv=>mk-on
      andoblood       = if_abap_behv=>mk-on
      abdomucous      = if_abap_behv=>mk-on
      abdoab          = if_abap_behv=>mk-on
      lympneck        = if_abap_behv=>mk-on
      lympaxill       = if_abap_behv=>mk-on
      lympgroin       = if_abap_behv=>mk-on
      lympab          = if_abap_behv=>mk-on
      lympoth         = if_abap_behv=>mk-on
      cardpedal       = if_abap_behv=>mk-on
      cardcarot       = if_abap_behv=>mk-on
      cardperi        = if_abap_behv=>mk-on
      cardab          = if_abap_behv=>mk-on
      neurcons        = if_abap_behv=>mk-on
      neurabnorgas    = if_abap_behv=>mk-on
      neurab          = if_abap_behv=>mk-on
      muscabnorg      = if_abap_behv=>mk-on
      muscdigital     = if_abap_behv=>mk-on
      muscwast        = if_abap_behv=>mk-on
      muscdefo        = if_abap_behv=>mk-on
      musclimit       = if_abap_behv=>mk-on
      muscab          = if_abap_behv=>mk-on
      skininsp        = if_abap_behv=>mk-on
      skinulcers      = if_abap_behv=>mk-on
      skinswel        = if_abap_behv=>mk-on
      skinnail        = if_abap_behv=>mk-on
      skinvari        = if_abap_behv=>mk-on
      skinwound       = if_abap_behv=>mk-on
      skinpalpa       = if_abap_behv=>mk-on
      skinindur       = if_abap_behv=>mk-on
      skinsubc        = if_abap_behv=>mk-on
      skinab          = if_abap_behv=>mk-on
      psycorien       = if_abap_behv=>mk-on
      psycappro       = if_abap_behv=>mk-on
      psycintact      = if_abap_behv=>mk-on
      psycab          = if_abap_behv=>mk-on
      breasinsp       = if_abap_behv=>mk-on
      breassymm       = if_abap_behv=>mk-on
      breasskin       = if_abap_behv=>mk-on
      breasnipple     = if_abap_behv=>mk-on
      breaspalp       = if_abap_behv=>mk-on
      breaslump       = if_abap_behv=>mk-on
      breastender     = if_abap_behv=>mk-on
      breasab         = if_abap_behv=>mk-on
      provdia         = if_abap_behv=>mk-on
      invstpl         = if_abap_behv=>mk-on
      maintreat       = if_abap_behv=>mk-on
      hosreq          = if_abap_behv=>mk-on
      hosest          = if_abap_behv=>mk-on
      zdate           = if_abap_behv=>mk-on
      ztime           = if_abap_behv=>mk-on
      followdate      = if_abap_behv=>mk-on


                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.
          ls_child-zuid      = wa_data-zuuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.

          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.
        ENDLOOP.



        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
          ENTITY zhims_i_zopd_oncology
            CREATE BY \_med
              AUTO FILL CID
              FIELDS ( medcinname route dosage value duration zwhen note )
              WITH VALUE #(
                FOR ls_c IN lt_child
                  ( %is_draft = if_abap_behv=>mk-on
                    %key      = wa_data-%key          " parent key
                    %target   = VALUE #(
                      ( %is_draft = if_abap_behv=>mk-on
                        medcinname = ls_c-medcinname
                        route      = ls_c-route
                        dosage     = ls_c-dosage
                        value      = ls_c-value
                        duration   = ls_c-duration
                        zwhen      = ls_c-zwhen
                        note       = ls_c-note
                        %control = VALUE #(
                          medcinname = if_abap_behv=>mk-on
                          route      = if_abap_behv=>mk-on
                          dosage     = if_abap_behv=>mk-on
                          value      = if_abap_behv=>mk-on
                          duration   = if_abap_behv=>mk-on
                          zwhen      = if_abap_behv=>mk-on
                          note       = if_abap_behv=>mk-on
                        )
                      )
                    )
                  )
              )
          REPORTED DATA(it_reported)
          FAILED DATA(it_failed)
          MAPPED DATA(it_mapped).



      ENDIF.
    ENDLOOP.






  ENDMETHOD.

*  METHOD mandatory_field_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zopd_oncology.
*    DATA reported_patient LIKE LINE OF reported-zhims_i_zopd_oncology.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_zopd_oncology IN LOCAL MODE
*    ENTITY zhims_i_zopd_oncology
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zopd_oncology
*                FROM VALUE #( ( %key = entity-%key  ) )
*                REQUEST permission_request
*                RESULT DATA(permission_result)
*                FAILED DATA(failed_permission_result)
*                REPORTED DATA(reported_permission_result).
*
*      LOOP AT components_permission_request INTO component_permission_request.
*
*        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
*        "So we have to retrieve the information for the current entity
*        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure
*
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuuid = entity-zuuid    ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zopd_oncology.
*
*          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
*          "add the value via assigning value to the field of a structure
*
*          CLEAR reported_patient.
*          reported_patient-%tky = entity-%tky.
*          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
*          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
*          DATA(error_lable) = CONV string( '' ).
*          TRY.
*              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_lable = error_name.
*          ENDTRY.
*          reported_patient-%msg = new_message_with_text(
*                                                           severity = if_abap_behv_message=>severity-error
*                                                           text       = |Mandatory field { error_lable } is Empty| ).
**        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').
*
*          APPEND reported_patient  TO reported-zhims_i_zopd_oncology.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_presc_ortho DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR zhimsiprescortho
        RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR zhimsiprescortho RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhimsiprescortho~print RESULT result.
    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescortho~setpredefined_data.

    METHODS system_datetime FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhimsiprescortho~system_datetime.
    METHODS fetchdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhimsiprescortho~fetchdata.
*    METHODS mandatory_field_check FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhimsiprescortho~mandatory_field_check.                  "prevdata.fetchdata
    METHODS earlynumbering_cba_med FOR NUMBERING
      IMPORTING entities FOR CREATE zhimsiprescortho\_med.
ENDCLASS.

CLASS lhc_zhims_i_presc_ortho IMPLEMENTATION.
  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ORTHO'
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

*    IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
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

    IF requested_authorizations-%action-print = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-print =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-print =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."
  ENDMETHOD.
  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'ORTHO'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE      ""------------------------------check here
    ENTITY zhimsiprescortho ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_ortho).
    LOOP AT  lt_ortho INTO DATA(ls_ortho).

      APPEND VALUE #(
    %tky = ls_ortho-%tky



   %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print  = COND #( WHEN ls_ortho-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD print.
    TYPES : BEGIN OF st_lrow2,
              skinspn TYPE string,
              skinspa TYPE string,
            END OF st_lrow2,
            BEGIN OF st_lrow3,
              skhnn TYPE string,
              skhna TYPE string,
            END OF st_lrow3,
            BEGIN OF st_lrow4,
              trunkn TYPE string,
              trunka TYPE string,
            END OF st_lrow4,
            BEGIN OF st_lrow5,
              skruen TYPE string,
              skruea TYPE string,
            END OF st_lrow5,
            BEGIN OF st_lrow6,
              skluen TYPE string,
              skluea TYPE string,
            END OF st_lrow6,
            BEGIN OF st_lrow7,
              skrlen TYPE string,
              skrlea TYPE string,
            END OF st_lrow7,
            BEGIN OF st_lrow8,
              skllen TYPE string,
              skllea TYPE string,
            END OF st_lrow8,
            BEGIN OF st_lrow10,
              skabn TYPE string,
            END OF st_lrow10.

    TYPES: BEGIN OF st_rrow2,
             nptestn TYPE string,
             nptesta TYPE string,
           END OF st_rrow2.
    TYPES: BEGIN OF st_rrow3,
             nptendonn TYPE string,
             nptendona TYPE string,
           END OF st_rrow3.
    TYPES: BEGIN OF st_rrow4,
             npsenn TYPE string,
             npsena TYPE string,
           END OF st_rrow4.
    TYPES: BEGIN OF st_rrow5,
             npornn TYPE string,
             nporna TYPE string,
           END OF st_rrow5.
    TYPES: BEGIN OF st_rrow6,
             npmoodn TYPE string,
             npmooda TYPE string,
           END OF st_rrow6.
    TYPES: BEGIN OF st_rrow8,
             npabn TYPE string,
           END OF st_rrow8.
    TYPES: BEGIN OF st_rrow10,
             lymphn TYPE string,
             lympha TYPE string,
           END OF st_rrow10.
    TYPES: BEGIN OF st_rrow12,
             lymphabn TYPE string,
           END OF st_rrow12.

    TYPES: BEGIN OF st_mus_row,
             muscn TYPE string,
             musca TYPE string,
           END OF st_mus_row.
    TYPES: BEGIN OF st_mus_row2,
             muscabn TYPE string,
           END OF st_mus_row2.
    TYPES: BEGIN OF st_brow2,
             hninpn  TYPE string,
             hninpa  TYPE string,
             srpinpn TYPE string,
             srpinpa TYPE string,
             ruinpn  TYPE string,
             ruinpa  TYPE string,
             luinpn  TYPE string,
             luinpa  TYPE string,
             rlinpn  TYPE string,
             rlinpa  TYPE string,
             llinpa  TYPE string,
             llinpn  TYPE string,
           END OF st_brow2.
    TYPES: BEGIN OF st_brow3,
             hnrann  TYPE string,
             hnrana  TYPE string,
             srprann TYPE string,
             srprana TYPE string,
             rurann  TYPE string,
             rurana  TYPE string,
             lurann  TYPE string,
             lurana  TYPE string,
             rlrann  TYPE string,
             rlrana  TYPE string,
             llrann  TYPE string,
             llrana  TYPE string,
           END OF st_brow3.
    TYPES: BEGIN OF st_brow4,
             hntestn  TYPE string,
             hntesta  TYPE string,
             srptestn TYPE string,
             srptesta TYPE string,
             rutestn  TYPE string,
             rutesta  TYPE string,
             lutestn  TYPE string,
             lutesta  TYPE string,
             rltestn  TYPE string,
             rltesta  TYPE string,
             lltestn  TYPE string,
             lltesta  TYPE string,
           END OF st_brow4.
    TYPES: BEGIN OF st_brow5,
             hnmusn  TYPE string,
             hnmusa  TYPE string,
             srpmusn TYPE string,
             srpmusa TYPE string,
             rumusn  TYPE string,
             rumusa  TYPE string,
             lumusn  TYPE string,
             lumusa  TYPE string,
             rlmusn  TYPE string,
             rlmusa  TYPE string,
             llmusn  TYPE string,
             llmusa  TYPE string,
           END OF st_brow5.

    TYPES: BEGIN OF st_brow6,
             bodyabn TYPE string,
           END OF st_brow6.
    TYPES: BEGIN OF st_med_row,
             medi_name TYPE string,
             route     TYPE string,
             dosage    TYPE string,
             value     TYPE string,
             duration  TYPE string,
             when      TYPE string,
           END OF st_med_row.
    TYPES : BEGIN OF ty_note,
              notetxt   TYPE c LENGTH 20,
              notevalue TYPE c LENGTH 1000,
            END OF ty_note.
    TYPES: BEGIN OF st_xml,
             opdbill       TYPE zpresc_ortho-opd_bill,
             uhid          TYPE zpresc_ortho-patientid,
             patname       TYPE string,
             docname       TYPE zpresc_ortho-doctorname,
             billdate      TYPE zpresc_ortho-opddate,
             patage        TYPE string,
             gender        TYPE zpresc_ortho-gender,
             vistdate      TYPE zpresc_ortho-zdate,
             payername     TYPE zpresc_ortho-payername,
             chiefvalue    TYPE string,
             present_his   TYPE string,
             allergy       TYPE string,
             nopain        TYPE string,
             pain          TYPE string,
             pain_m_n      TYPE string,
             pain_m_y      TYPE string,
             pain_scoretxt TYPE string,
             pain_score    TYPE string,
             past_medi     TYPE string,
             family_hist   TYPE string,
             social_hist   TYPE string,
             current_medi  TYPE string,
             bp            TYPE string,
             temp          TYPE string,
             rr            TYPE string,
             pulse         TYPE string,
             height        TYPE string,
             weight        TYPE string,
             " Start changed by Ishani Jana
             spo2          TYPE string,
             capbldgluco   TYPE string,
             bmi           TYPE string,
             headcircum    TYPE string,
             bodysur       TYPE string,
             painscore     TYPE string,
             " End changed by Ishani Jana
*             nuyes         TYPE string,
*             nuno          TYPE string,
             appearance    TYPE string,

             lrow2         TYPE STANDARD TABLE OF st_lrow2 WITH EMPTY KEY,
             lrow3         TYPE STANDARD TABLE OF st_lrow3 WITH EMPTY KEY,
             lrow4         TYPE STANDARD TABLE OF st_lrow4 WITH EMPTY KEY,
             lrow5         TYPE STANDARD TABLE OF st_lrow5 WITH EMPTY KEY,
             lrow6         TYPE STANDARD TABLE OF st_lrow6 WITH EMPTY KEY,
             lrow7         TYPE STANDARD TABLE OF st_lrow7 WITH EMPTY KEY,
             lrow8         TYPE STANDARD TABLE OF st_lrow8 WITH EMPTY KEY,
             lrow10        TYPE STANDARD TABLE OF st_lrow10 WITH EMPTY KEY,
*             skabn         TYPE string,

             rrow2         TYPE STANDARD TABLE OF st_rrow2 WITH EMPTY KEY,
             rrow3         TYPE STANDARD TABLE OF st_rrow3 WITH EMPTY KEY,
             rrow4         TYPE STANDARD TABLE OF st_rrow4 WITH EMPTY KEY,
             rrow5         TYPE STANDARD TABLE OF st_rrow5 WITH EMPTY KEY,
             rrow6         TYPE STANDARD TABLE OF st_rrow6 WITH EMPTY KEY,
*             npabn         TYPE string,
             rrow8         TYPE STANDARD TABLE OF st_rrow8 WITH EMPTY KEY,
             rrow10        TYPE STANDARD TABLE OF st_rrow10 WITH EMPTY KEY,
             rrow12        TYPE STANDARD TABLE OF st_rrow12 WITH EMPTY KEY,
*             lymphabn      TYPE string,

             mus_row       TYPE STANDARD TABLE OF st_mus_row WITH EMPTY KEY,
             mus_row2      TYPE STANDARD TABLE OF st_mus_row2 WITH EMPTY KEY,

             brow2         TYPE STANDARD TABLE OF st_brow2 WITH EMPTY KEY,
             brow3         TYPE STANDARD TABLE OF st_brow3 WITH EMPTY KEY,
             brow4         TYPE STANDARD TABLE OF st_brow4 WITH EMPTY KEY,
             brow5         TYPE STANDARD TABLE OF st_brow5 WITH EMPTY KEY,
             brow6         TYPE STANDARD TABLE OF st_brow6 WITH EMPTY KEY,

             prdiago       TYPE string,
             invsplan      TYPE string,
             med_row       TYPE STANDARD TABLE OF st_med_row WITH EMPTY KEY,
             note          TYPE STANDARD TABLE OF ty_note WITH NON-UNIQUE DEFAULT KEY,
             mainlines     TYPE string,
             hr_yes        TYPE string,
             hr_no         TYPE string,
             hr_stay       TYPE string,
             remarks       TYPE string,
             ifoth         TYPE string,
             followdate    TYPE string,
             docname_f     TYPE string,
             degree        TYPE string,
             reg_no        TYPE string,
             date          TYPE sydate,
             time          TYPE syuzeit,
             signature     TYPE xstring,
           END OF st_xml.

    DATA: lt_xml TYPE TABLE OF st_xml,
          wa_xml TYPE st_xml.
    DATA: lt_lrow2    TYPE TABLE OF st_lrow2,
          wa_lrow2    TYPE st_lrow2,
          lt_lrow3    TYPE TABLE OF st_lrow3,
          wa_lrow3    TYPE st_lrow3,
          lt_lrow4    TYPE TABLE OF st_lrow4,
          wa_lrow4    TYPE st_lrow4,
          lt_lrow5    TYPE TABLE OF st_lrow5,
          wa_lrow5    TYPE st_lrow5,
          lt_lrow6    TYPE TABLE OF st_lrow6,
          wa_lrow6    TYPE st_lrow6,
          lt_lrow7    TYPE TABLE OF st_lrow7,
          wa_lrow7    TYPE st_lrow7,
          lt_lrow8    TYPE TABLE OF st_lrow8,
          wa_lrow8    TYPE st_lrow8,
          lt_lrow10   TYPE TABLE OF st_lrow10,
          wa_lrow10   TYPE st_lrow10,

          lt_rrow2    TYPE TABLE OF st_rrow2,
          wa_rrow2    TYPE st_rrow2,
          lt_rrow3    TYPE TABLE OF st_rrow3,
          wa_rrow3    TYPE st_rrow3,
          lt_rrow4    TYPE TABLE OF st_rrow4,
          wa_rrow4    TYPE st_rrow4,
          lt_rrow5    TYPE TABLE OF st_rrow5,
          wa_rrow5    TYPE st_rrow5,
          lt_rrow6    TYPE TABLE OF st_rrow6,
          wa_rrow6    TYPE st_rrow6,
          lt_rrow8    TYPE TABLE OF st_rrow8,
          wa_rrow8    TYPE st_rrow8,
          lt_rrow10   TYPE TABLE OF st_rrow10,
          wa_rrow10   TYPE st_rrow10,
          lt_rrow12   TYPE TABLE OF st_rrow12,
          wa_rrow12   TYPE st_rrow12,

          lt_brow2    TYPE TABLE OF st_brow2,
          wa_brow2    TYPE st_brow2,
          lt_brow3    TYPE TABLE OF st_brow3,
          wa_brow3    TYPE st_brow3,
          lt_brow4    TYPE TABLE OF st_brow4,
          wa_brow4    TYPE st_brow4,
          lt_brow5    TYPE TABLE OF st_brow5,
          wa_brow5    TYPE st_brow5,
          lt_brow6    TYPE TABLE OF st_brow6,
          wa_brow6    TYPE st_brow6,


          lt_mus_row  TYPE TABLE OF st_mus_row,
          wa_mus_row  TYPE st_mus_row,
          lt_mus_row2 TYPE TABLE OF st_mus_row2,
          wa_mus_row2 TYPE st_mus_row2.
    DATA : lt_med_row TYPE TABLE OF st_med_row,
           wa_med_row TYPE st_med_row.
    DATA: wa_note TYPE ty_note,
          it_note TYPE TABLE OF ty_note.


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
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
    DATA: lv_cdate TYPE datum .

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.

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

    READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
    ENTITY zhimsiprescortho
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_presc_ortho).

    READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
    ENTITY zhimsiprescortho BY \_med
    ALL FIELDS
    WITH CORRESPONDING #( it_presc_ortho )
    RESULT DATA(it_ortho_med).

    LOOP AT it_presc_ortho ASSIGNING FIELD-SYMBOL(<fs_presc_ortho_pdf>).
      SELECT SINGLE * FROM zhims_i_zopd_nursing_station WHERE opdbill = @<fs_presc_ortho_pdf>-opdbill INTO @DATA(ls_nurs_detl).
      SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_presc_ortho_pdf>-opdbill INTO @DATA(ls_payer).
      SELECT SINGLE * FROM zclinic_book WHERE opd_id = @<fs_presc_ortho_pdf>-opdbill AND doctorid = @<fs_presc_ortho_pdf>-doctorid INTO @DATA(ls_clinic).
      SELECT SINGLE * FROM zpatient_reg
      WHERE customerid EQ @<fs_presc_ortho_pdf>-patientid
      INTO  @DATA(ls_patreg).
      DATA(obj_class) = NEW zdate_to_age(  ).
      lv_cdate = sys_date.
      obj_class->date_to_age( EXPORTING i_from_date = ls_patreg-zdob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.
      SHIFT ls_patreg-zage LEFT DELETING LEADING '0'.
      IF ls_patreg-zdob IS NOT INITIAL.
        IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
          CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
          CONCATENATE e_day 'Day(s)' INTO wa_xml-patage SEPARATED BY space.
        ENDIF.
      ELSE.
        CONCATENATE ls_patreg-zage ls_patreg-zage_unit INTO wa_xml-patage SEPARATED BY space.
      ENDIF.
      CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO wa_xml-patname SEPARATED BY space.

      wa_xml-opdbill        = <fs_presc_ortho_pdf>-opdbill.
      wa_xml-docname        = ls_clinic-docname.
      wa_xml-billdate       = ls_payer-zdate.
      wa_xml-uhid           = <fs_presc_ortho_pdf>-patientid.
      wa_xml-gender         = ls_patreg-zgender.
      wa_xml-vistdate       = ls_clinic-book_date.
      wa_xml-payername      = ls_payer-payername.
      wa_xml-chiefvalue     =  <fs_presc_ortho_pdf>-chiefcomp.
      wa_xml-present_his    = <fs_presc_ortho_pdf>-histprstill.
      wa_xml-allergy    = <fs_presc_ortho_pdf>-allergy.

      IF <fs_presc_ortho_pdf>-painscrn = 'YES'.
        wa_xml-nopain        = '0'.
        wa_xml-pain          = '1'.
        wa_xml-pain_scoretxt = 'Pain Score:'.
        wa_xml-pain_score    = <fs_presc_ortho_pdf>-painscore.
      ENDIF.
      IF <fs_presc_ortho_pdf>-painmanage = 'YES'.
        wa_xml-pain_m_n      = '0'.
        wa_xml-pain_m_y      = '1'.
      ELSEIF <fs_presc_ortho_pdf>-painmanage = 'NO'.
        wa_xml-pain_m_n      = '1'.
        wa_xml-pain_m_y      = '0'.
      ENDIF.

      wa_xml-past_medi =  <fs_presc_ortho_pdf>-pastmedhist.
      wa_xml-family_hist = <fs_presc_ortho_pdf>-familyhist.
      wa_xml-social_hist =  <fs_presc_ortho_pdf>-socialhist.
      wa_xml-current_medi = <fs_presc_ortho_pdf>-currmedi.
      wa_xml-bp = <fs_presc_ortho_pdf>-phybp.
      wa_xml-temp = <fs_presc_ortho_pdf>-phytemp.
      wa_xml-rr = <fs_presc_ortho_pdf>-phyresp.
      wa_xml-pulse = <fs_presc_ortho_pdf>-phypulse.
      wa_xml-height = <fs_presc_ortho_pdf>-phyheight.
      wa_xml-weight = <fs_presc_ortho_pdf>-phyweight.
      " Start changed by Ishani Jana
      wa_xml-spo2        = <fs_presc_ortho_pdf>-physpo2.
      wa_xml-capbldgluco = <fs_presc_ortho_pdf>-phycapbldgluco.
      wa_xml-bmi         = <fs_presc_ortho_pdf>-phybmi.
      wa_xml-headcircum  = <fs_presc_ortho_pdf>-phyheadcircum.
      wa_xml-bodysur     = <fs_presc_ortho_pdf>-phybodysur.
      wa_xml-painscore   = <fs_presc_ortho_pdf>-phypainscore.
      " End changed by Ishani Jana
      wa_xml-appearance = <fs_presc_ortho_pdf>-genapper.
*       Left
      IF <fs_presc_ortho_pdf>-skininsp = 'NORMAL'.
        wa_lrow2-skinspn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skininsp = 'ABNORMAL'.
        wa_lrow2-skinspa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-skinhn = 'NORMAL'.
        wa_lrow3-skhnn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skinhn = 'ABNORMAL'.
        wa_lrow3-skhna = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-skintrunk = 'NORMAL'.
        wa_lrow4-trunkn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skintrunk = 'ABNORMAL'.
        wa_lrow4-trunka = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-skinrue = 'NORMAL'.
        wa_lrow5-skruen = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skinrue = 'ABNORMAL'.
        wa_lrow5-skruea = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-skinlue = 'NORMAL'.
        wa_lrow6-skluen = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skinlue = 'ABNORMAL'.
        wa_lrow6-skluea = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-skinrle = 'NORMAL'.
        wa_lrow7-skrlen = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skinrle = 'ABNORMAL'.
        wa_lrow7-skrlea = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-skinlle = 'NORMAL'.
        wa_lrow8-skllen = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-skinlle = 'ABNORMAL'.
        wa_lrow8-skllea = 'ABNORMAL'.
      ENDIF.

      wa_lrow10-skabn = <fs_presc_ortho_pdf>-skinabn.

      APPEND wa_lrow2  TO  lt_lrow2.
      APPEND wa_lrow3  TO  lt_lrow3.
      APPEND wa_lrow4  TO  lt_lrow4.
      APPEND wa_lrow5  TO  lt_lrow5.
      APPEND wa_lrow6  TO  lt_lrow6.
      APPEND wa_lrow7  TO  lt_lrow7.
      APPEND wa_lrow8  TO  lt_lrow8.
      APPEND wa_lrow10  TO  lt_lrow10.
      MOVE-CORRESPONDING lt_lrow2    TO wa_xml-lrow2.
      MOVE-CORRESPONDING lt_lrow3    TO wa_xml-lrow3.
      MOVE-CORRESPONDING lt_lrow4    TO wa_xml-lrow4.
      MOVE-CORRESPONDING lt_lrow5    TO wa_xml-lrow5.
      MOVE-CORRESPONDING lt_lrow6    TO wa_xml-lrow6.
      MOVE-CORRESPONDING lt_lrow7    TO wa_xml-lrow7.
      MOVE-CORRESPONDING lt_lrow8    TO wa_xml-lrow8.
      MOVE-CORRESPONDING lt_lrow10    TO wa_xml-lrow10.
*      wa_xml-skabn = <fs_presc_ortho_pdf>-SkinAbn.

*      Right
      IF <fs_presc_ortho_pdf>-nptest = 'NORMAL'.
        wa_rrow2-nptestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-nptest = 'ABNORMAL'.
        wa_rrow2-nptesta = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-nptendon = 'NORMAL'.
        wa_rrow3-nptendonn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-nptendon = 'ABNORMAL'.
        wa_rrow3-nptendona = 'ABNORMAL'.
      ENDIF.
      IF <fs_presc_ortho_pdf>-npsensation = 'NORMAL'.
        wa_rrow4-npsenn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-npsensation = 'ABNORMAL'.
        wa_rrow4-npsena = 'ABNORMAL'.
      ENDIF.
      IF <fs_presc_ortho_pdf>-nporientation = 'NORMAL'.
        wa_rrow5-npornn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-nporientation = 'ABNORMAL'.
        wa_rrow5-npornn = 'ABNORMAL'.
      ENDIF.
      IF <fs_presc_ortho_pdf>-npmood = 'NORMAL'.
        wa_rrow6-npmoodn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-npmood = 'ABNORMAL'.
        wa_rrow6-npmooda = 'ABNORMAL'.
      ENDIF.
      wa_rrow8-npabn = <fs_presc_ortho_pdf>-npabn.

      IF <fs_presc_ortho_pdf>-lmpalp = 'NORMAL'.
        wa_rrow10-lymphn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-lmpalp = 'ABNORMAL'.
        wa_rrow10-lympha = 'ABNORMAL'.
      ENDIF.

      wa_rrow12-lymphabn = <fs_presc_ortho_pdf>-lmabn.

      APPEND wa_rrow2  TO  lt_rrow2.
      APPEND wa_rrow3  TO  lt_rrow3.
      APPEND wa_rrow4  TO  lt_rrow4.
      APPEND wa_rrow5  TO  lt_rrow5.
      APPEND wa_rrow6  TO  lt_rrow6.
      APPEND wa_rrow8  TO  lt_rrow8.
      APPEND wa_rrow10  TO  lt_rrow10.
      APPEND wa_rrow12  TO  lt_rrow12.
      MOVE-CORRESPONDING lt_rrow2    TO wa_xml-rrow2.
      MOVE-CORRESPONDING lt_rrow3    TO wa_xml-rrow3.
      MOVE-CORRESPONDING lt_rrow4    TO wa_xml-rrow4.
      MOVE-CORRESPONDING lt_rrow5    TO wa_xml-rrow5.
      MOVE-CORRESPONDING lt_rrow6    TO wa_xml-rrow6.
      MOVE-CORRESPONDING lt_rrow8    TO wa_xml-rrow8.
      MOVE-CORRESPONDING lt_rrow10    TO wa_xml-rrow10.
      MOVE-CORRESPONDING lt_rrow12    TO wa_xml-rrow12.

      IF <fs_presc_ortho_pdf>-gaitsta = 'NORMAL'.
        wa_mus_row-muscn = 'NORMAL'.
*        wa_mus_row-muscabn = <fs_presc_ortho_pdf>-GaitAbn.
      ELSEIF <fs_presc_ortho_pdf>-gaitsta = 'ABNORMAL'.
        wa_mus_row-musca = 'ABNORMAL'.
      ENDIF.

      wa_mus_row2-muscabn = <fs_presc_ortho_pdf>-gaitabn.

      APPEND wa_mus_row  TO  lt_mus_row.
      MOVE-CORRESPONDING lt_mus_row TO wa_xml-mus_row.
      APPEND wa_mus_row2  TO  lt_mus_row2.
      MOVE-CORRESPONDING lt_mus_row2 TO wa_xml-mus_row2.

      IF <fs_presc_ortho_pdf>-hninsp = 'NORMAL'.
        wa_brow2-hninpn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-hninsp = 'ABNORMAL'.
        wa_brow2-hninpa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-srpinsp = 'NORMAL'.
        wa_brow2-srpinpn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-srpinsp = 'ABNORMAL'.
        wa_brow2-srpinpa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-rueinsp = 'NORMAL'.
        wa_brow2-ruinpn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-rueinsp = 'ABNORMAL'.
        wa_brow2-ruinpa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-lueinsp = 'NORMAL'.
        wa_brow2-luinpn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-lueinsp = 'ABNORMAL'.
        wa_brow2-luinpa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-rleinsp = 'NORMAL'.
        wa_brow2-rlinpn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-srpinsp = 'ABNORMAL'.
        wa_brow2-rlinpa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-lleinsp = 'NORMAL'.
        wa_brow2-llinpn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-lleinsp = 'ABNORMAL'.
        wa_brow2-llinpa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-hnmove = 'NORMAL'.
        wa_brow3-hnrann = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-hnmove = 'ABNORMAL'.
        wa_brow3-hnrana = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-srpmove = 'NORMAL'.
        wa_brow3-srprann = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-srpmove = 'ABNORMAL'.
        wa_brow3-srprana = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-ruemove = 'NORMAL'.
        wa_brow3-rurann = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-ruemove = 'ABNORMAL'.
        wa_brow3-rurana = 'ABNORMAL'.
      ENDIF.
      IF <fs_presc_ortho_pdf>-luemove = 'NORMAL'.
        wa_brow3-lurann = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-luemove = 'ABNORMAL'.
        wa_brow3-lurana = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-rlemove = 'NORMAL'.
        wa_brow3-rlrann = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-rlemove = 'ABNORMAL'.
        wa_brow3-rlrana = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-llemove = 'NORMAL'.
        wa_brow3-llrann = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-llemove = 'ABNORMAL'.
        wa_brow3-llrana = 'ABNORMAL'.
      ENDIF.

******
      IF <fs_presc_ortho_pdf>-hnstability = 'NORMAL'.
        wa_brow4-hntestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-hnstability = 'ABNORMAL'.
        wa_brow4-hntesta = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-srpstability = 'NORMAL'.
        wa_brow4-srptestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-srpstability = 'ABNORMAL'.
        wa_brow4-srptesta = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-ruestability = 'NORMAL'.
        wa_brow4-rutestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-ruestability = 'ABNORMAL'.
        wa_brow4-rutesta = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-luestability = 'NORMAL'.
        wa_brow4-lutestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-luestability = 'ABNORMAL'.
        wa_brow4-lutesta = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-rlestability = 'NORMAL'.
        wa_brow4-rltestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-hnstability = 'ABNORMAL'.
        wa_brow4-rltesta = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-llestability = 'NORMAL'.
        wa_brow4-lltestn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-llestability = 'ABNORMAL'.
        wa_brow4-lltesta = 'ABNORMAL'.
      ENDIF.
*******

      IF <fs_presc_ortho_pdf>-hnmuscle = 'NORMAL'.
        wa_brow5-hnmusn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-hnmuscle = 'ABNORMAL'.
        wa_brow5-hnmusa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-srpmuscle = 'NORMAL'.
        wa_brow5-srpmusn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-srpmuscle = 'ABNORMAL'.
        wa_brow5-srpmusa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-ruemuscle = 'NORMAL'.
        wa_brow5-rumusn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-ruemuscle = 'ABNORMAL'.
        wa_brow5-rumusa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-luemuscle = 'NORMAL'.
        wa_brow5-lumusn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-luemuscle = 'ABNORMAL'.
        wa_brow5-lumusa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-rlemuscle = 'NORMAL'.
        wa_brow5-rlmusn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-rlemuscle = 'ABNORMAL'.
        wa_brow5-rlmusa = 'ABNORMAL'.
      ENDIF.

      IF <fs_presc_ortho_pdf>-llemuscle = 'NORMAL'.
        wa_brow5-llmusn = 'NORMAL'.
      ELSEIF <fs_presc_ortho_pdf>-llemuscle = 'ABNORMAL'.
        wa_brow5-llmusa = 'ABNORMAL'.
      ENDIF.

      wa_brow6-bodyabn = <fs_presc_ortho_pdf>-musabn.

      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_ortho_pdf>-zcreatedby INTO @wa_xml-signature.

      APPEND wa_brow2  TO  lt_brow2.
      APPEND wa_brow3  TO  lt_brow3.
      APPEND wa_brow4  TO  lt_brow4.
      APPEND wa_brow5  TO  lt_brow5.
      APPEND wa_brow6  TO  lt_brow6.

      MOVE-CORRESPONDING lt_brow2    TO wa_xml-brow2.
      MOVE-CORRESPONDING lt_brow3    TO wa_xml-brow3.
      MOVE-CORRESPONDING lt_brow4    TO wa_xml-brow4.
      MOVE-CORRESPONDING lt_brow5    TO wa_xml-brow5.
      MOVE-CORRESPONDING lt_brow6    TO wa_xml-brow6.

      wa_xml-prdiago = <fs_presc_ortho_pdf>-pfdiagnosis.
      wa_xml-invsplan = <fs_presc_ortho_pdf>-treatinves.
      SORT : it_ortho_med BY slno ASCENDING.
      DATA(note_flag) = 1.
      LOOP AT it_ortho_med ASSIGNING FIELD-SYMBOL(<fs_presc_ortho_med>) .
        wa_med_row-medi_name = <fs_presc_ortho_med>-medcinname.
        wa_med_row-route = <fs_presc_ortho_med>-route.
        wa_med_row-value = <fs_presc_ortho_med>-value.
        wa_med_row-dosage = <fs_presc_ortho_med>-dosage.
        wa_med_row-duration = <fs_presc_ortho_med>-duration.
        wa_med_row-when = <fs_presc_ortho_med>-zwhen.
        IF <fs_presc_ortho_med>-note IS NOT INITIAL.
          IF note_flag = 1.
            wa_note-notetxt = 'NOTE :'.
            note_flag += 1.
          ENDIF.
          CONCATENATE <fs_presc_ortho_med>-medcinname ':' <fs_presc_ortho_med>-note INTO wa_note-notevalue SEPARATED BY space.
          APPEND wa_note TO it_note.
          CLEAR:  wa_note.
        ENDIF.
        APPEND wa_med_row  TO  lt_med_row.
      ENDLOOP.
      MOVE-CORRESPONDING lt_med_row    TO wa_xml-med_row.
      MOVE-CORRESPONDING it_note TO wa_xml-note.

*      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @<fs_presc_ortho_pdf>-Doctorid
*      INTO @DATA(doc_details).

      SELECT SINGLE * FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_ortho_pdf>-zcreatedby INTO @DATA(user_details).
      SELECT SINGLE * FROM zvh_doctors WHERE doctorid = @user_details-doctorid
      INTO @DATA(doc_details).

      wa_xml-remarks = <fs_presc_ortho_pdf>-remarks.
      wa_xml-ifoth = <fs_presc_ortho_pdf>-ifother.
      wa_xml-followdate = <fs_presc_ortho_pdf>-followdate.

      wa_xml-docname_f = doc_details-doctorname.
      wa_xml-degree = doc_details-doctordegree.
      wa_xml-reg_no = doc_details-doctorreg.



      wa_xml-mainlines = <fs_presc_ortho_pdf>-treatmain.
      wa_xml-prdiago = <fs_presc_ortho_pdf>-pfdiagnosis.
      IF <fs_presc_ortho_pdf>-hosrequir = 'YES'.
        wa_xml-hr_yes = '1'.
        wa_xml-hr_no = '0'.
        wa_xml-hr_stay = <fs_presc_ortho_pdf>-hosstay.
      ELSEIF <fs_presc_ortho_pdf>-hosrequir = 'NO'.
        wa_xml-hr_yes = '0'.
        wa_xml-hr_no = '1'.
      ENDIF.

      wa_xml-date = sys_date.
      wa_xml-time = systime_local.
      SELECT SINGLE attachment FROM zdoctor_sign WHERE doctoruserid = @<fs_presc_ortho_pdf>-zcreatedby INTO @wa_xml-signature.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_doc_presc_orthopedic SOURCE root = wa_xml  RESULT XML lo_xml_conv2.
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

* Start Changes by Ishani Jana

      " Prepare form name based on location
      DATA(lv_form_name) = COND string( WHEN ls_patreg-zloc_detl = 'KOLKATA'
                                         THEN 'ZHIMS_DOC_ORTHOPEDIC_V2'
                                        WHEN ls_patreg-zloc_detl = 'SILIGURI'
                                         THEN 'ZSL_ORTHOPEDIC' ).

      " Dynamically construct the endpoint string (Note the shorter URL path here)
      DATA(lv_endpoint1) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }|.

* End Changes by Ishani Jana

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
          cl_http_destination_provider=>create_by_url( lv_endpoint1 ).           " Added by Ishani Jana
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_ORTHOPEDIC_V2' ).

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
*          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZHIMS_DOC_ORTHOPEDIC_V2/templates/ZHIMS_DOC_ORTHOPEDIC_V2' ).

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

      <fs_presc_ortho_pdf>-attachment = lv_pdf.
      <fs_presc_ortho_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_presc_ortho_pdf>-opdbill  '.PDF' INTO <fs_presc_ortho_pdf>-filename.


*      MODIFY it_presc_nephro FROM <fs_presc_nephro_pdf> TRANSPORTING attachment mimetype filename WHERE zuid EQ <fs_presc_nephro_pdf>-zuid.
*      MODIFY ENTITIES OF zhims_i_presc_nephro IN LOCAL MODE
*      ENTITY ZhimsIPrescNephro
*      UPDATE FIELDS ( attachment mimetype filename  )
*      WITH CORRESPONDING #( it_presc_nephro )
*      REPORTED DATA(report_pdf)
*      FAILED DATA(failed_pdf).

      MODIFY ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
      ENTITY zhimsiprescortho
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_presc_ortho )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
      ENTITY zhimsiprescortho
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).

    ENDLOOP.

  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
  ENTITY zhimsiprescortho ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    LOOP AT it_nursing INTO DATA(wa_nurse).

      SELECT SINGLE * FROM zvh_opd_bill WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_pat_detl).
      SELECT SINGLE * FROM zopd_nurse_presc WHERE opdbill = @wa_nurse-opdbill INTO @DATA(ls_nur_detl).

      IF ls_nur_detl-painscore IS NOT INITIAL.
        DATA(pain_screen) = 'YES'.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
      ENTITY zhimsiprescortho
      UPDATE FIELDS ( patientname
                      gender
                      patientid
                      opddate
                      doctorname
                      doctorid
                      age
                      ageunit
                      payername
                      phybp
                      phytemp
                      phyresp
                      phyheight
                      phyweight
                      " Start changed by Ishani Jana
                      physpo2
                      phycapbldgluco
                      phybmi
                      phyheadcircum
                      phybodysur
                      phypainscore
                      " End changed by Ishani Jana
                      phypulse
                      phynote
                      painscore
                      painscrn )
      WITH VALUE #( ( %key = wa_nurse-%key
                      %is_draft = wa_nurse-%is_draft
                      patientname      = ls_pat_detl-patientname
                      gender           = ls_pat_detl-gender
                      patientid        = ls_pat_detl-patientid
                      opddate          = ls_pat_detl-opddate
                      doctorname       = ls_pat_detl-doctorname
                      doctorid         = ls_pat_detl-doctorid
                      age              = ls_pat_detl-age
                      ageunit         = ls_pat_detl-age_unit
                      payername        = ls_pat_detl-payername
                      phybp           =  ls_nur_detl-bodypres
                      phytemp         =  ls_nur_detl-bodytemp
                      phyresp         =  ls_nur_detl-resprate
*                      PhyCharacter = ls_nur_detl- // Need clarity
                      phyheight       =  ls_nur_detl-height
                      phyweight       =  ls_nur_detl-weight
                      " Start changed by Ishani Jana
                      physpo2         =  ls_nur_detl-spo2
                      phycapbldgluco  =  ls_nur_detl-capbldgluco
                      phybmi          =  ls_nur_detl-bmi
                      phyheadcircum   =  ls_nur_detl-headcircum
                      phybodysur      =  ls_nur_detl-bodysur
                      phypainscore    =  ls_nur_detl-painscore
                      " End changed by Ishani Jana
                      phypulse        =  ls_nur_detl-pulse
                      phynote        =  ls_nur_detl-emrnote
                      painscore      = ls_nur_detl-painscore
                      painscrn       = pain_screen
                  %control  = VALUE #(
                      patientname      = if_abap_behv=>mk-on
                      gender           = if_abap_behv=>mk-on
                      patientid        = if_abap_behv=>mk-on
                      opddate          = if_abap_behv=>mk-on
                      doctorname       = if_abap_behv=>mk-on
                      doctorid         = if_abap_behv=>mk-on
                      age              = if_abap_behv=>mk-on
                      ageunit          = if_abap_behv=>mk-on
                      payername        = if_abap_behv=>mk-on
                      phybp            = if_abap_behv=>mk-on
                      phytemp          = if_abap_behv=>mk-on
                      phyresp          = if_abap_behv=>mk-on
                      phyheight        = if_abap_behv=>mk-on
                      phyweight        = if_abap_behv=>mk-on
                      " Start changed by Ishani Jana
                      physpo2          = if_abap_behv=>mk-on
                      phycapbldgluco   = if_abap_behv=>mk-on
                      phybmi           = if_abap_behv=>mk-on
                      phyheadcircum    = if_abap_behv=>mk-on
                      phybodysur       = if_abap_behv=>mk-on
                      phypainscore     = if_abap_behv=>mk-on
                      " End changed by Ishani Jana
                      phypulse         = if_abap_behv=>mk-on
                      phynote          = if_abap_behv=>mk-on
                      painscore        = if_abap_behv=>mk-on
                      painscrn         = if_abap_behv=>mk-on


                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD system_datetime.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).

    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
      ENTITY zhimsiprescortho ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_nursing).
    MODIFY ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
      ENTITY zhimsiprescortho
      UPDATE FIELDS ( zdate ztime )
      WITH VALUE #( FOR ls_nurs IN it_nursing (
                                                %key = ls_nurs-%key
                                                %is_draft = ls_nurs-%is_draft
                                                zdate = sys_date
                                                ztime =  systime_local
                                                %control = VALUE #(
                                                zdate = if_abap_behv=>mk-on
                                                ztime =  if_abap_behv=>mk-on
                                                 ) ) ).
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

  METHOD earlynumbering_cba_med.
    SELECT opdbill, slno, zuid FROM zorthop_meddt
   FOR ALL ENTRIES IN @entities
   WHERE opdbill = @entities-opdbill
   AND zuid = @entities-zuid
    INTO TABLE @DATA(lt_tab).
    DATA lv_itemno TYPE zopd_doc_ser-slno.
    DATA lv_s TYPE zopd_doc_ser-slno.                              "" added
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM zplastic_med
       WHERE opd_bill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_db).

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opdbill = @ls_final_key-opdbill
       AND zuid = @ls_final_key-zuid
       INTO @DATA(lv_itemno_dt).

      SORT : ls_final_key-%target BY slno ASCENDING.
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          lv_itemno = lv_itemno_dt + 1.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.

        IF lt_tab IS NOT INITIAL.               ""added
          ls_item-slno = lv_itemno.
        ELSE.
          lv_s = lv_s + 1.
          ls_item-slno = lv_s.
        ENDIF.



        ls_item-opdbill = ls_final_key-opdbill.
        ls_item-zuid = ls_final_key-zuid.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_opd_orthopedic_med.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.
  ENDMETHOD.


  METHOD fetchdata.    "" -----------------------------------------------------added on 06.11.2025

    READ ENTITIES OF zhims_i_presc_ortho  IN LOCAL MODE    ""zopd_i_cardio_thoracic
    ENTITY  zhimsiprescortho                     "" zopd_i_cardio_thoracic
    ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_data).

    LOOP AT it_data INTO DATA(wa_data).

      IF it_data[ 1 ]-prevdata = 'Yes'.                     ""fetchm

        SELECT patient_id FROM zopd_bill
        FOR ALL ENTRIES IN @keys
          WHERE opd_bill = @keys-opdbill
          INTO  @DATA(it_pat).
        ENDSELECT.

        SELECT * FROM zpresc_ortho                     "  zopd_card_thaor
        WHERE patientid  = @it_pat
        INTO TABLE @DATA(it_card).

        SORT it_card BY zcreatedat DESCENDING.

        READ TABLE it_card INDEX 1 INTO DATA(ls_card).

**-------------Child -----------------------------*


        READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE                  "" zopd_i_cardio_thoracic
        ENTITY zhimsiprescortho BY \_med
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child).


        SELECT * FROM zorthop_med            ""zorthop_meddt                                            "zopd_card_th_med      ""chk
        WHERE opd_bill = @ls_card-opd_bill
        INTO TABLE @DATA(it_item).

        SORT it_item BY slno ASCENDING.

*        *---------------------------------------Parent --------------------------------------
        MODIFY ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
           ENTITY  zhimsiprescortho                                                          ""zopd_i_cardio_thoracic
           UPDATE FIELDS ( injhisttxt  chiefcomp  histprstill  allergy painscrn  painscore painmanage  pastmedhist familyhist socialhist
                           currmedi    genapper
                          skininsp  skinhn skintrunk skinrue  skinlue  skinrle  skinlle  skinabn  nptest  nptendon  npsensation
                          nporientation  npmood  npabn  lmpalp lmabn  gaitsta   gaitabn  hninsp  hnmove  hnstability
                           hnmuscle  srpinsp  srpmove  srpstability   srpmuscle  rueinsp  ruemove  ruestability  ruemuscle
                          lueinsp  luemove  luestability  luemuscle  rleinsp  rlemove  rlestability  rlemuscle  lleinsp
                          llemove llestability   llemuscle  musabn  pfdiagnosis  treatinves  hosrequir  hosstay  treatmain
                          zdate  ztime  remarks   ifother followdate )




           WITH VALUE #( ( %key      = wa_data-%key
                           %is_draft = wa_data-%is_draft

                           injhisttxt  = ls_card-inj_hist_txt
                           chiefcomp       = ls_card-chief_comp
                           histprstill    = ls_card-hist_prst_ill
                           allergy          = ls_card-allergy
                           painscrn         = ls_card-pain_scrn
                           painscore       = ls_card-pain_score
                           painmanage      = ls_card-pain_manage
                           pastmedhist    = ls_card-past_med_hist
                           familyhist      = ls_card-family_hist
                           socialhist      = ls_card-social_hist
                           currmedi        = ls_card-curr_medi

                           genapper       = ls_card-gen_apper
                           skininsp      = ls_card-skin_insp
                           skinhn         = ls_card-skin_hn
                           skintrunk       = ls_card-skin_trunk
                           skinrue         = ls_card-skin_rue
                           skinlue        = ls_card-skin_lue
                           skinrle         = ls_card-skin_rle
                           skinlle        = ls_card-skin_lle
                           skinabn        = ls_card-skin_abn
                           nptest         = ls_card-np_test
                           nptendon       = ls_card-np_tendon
                           npsensation     = ls_card-np_sensation
                           nporientation     = ls_card-np_orientation
                           npmood           = ls_card-np_mood
                           npabn           = ls_card-np_abn
                           lmpalp          = ls_card-lm_palp
                           lmabn          = ls_card-lm_abn
                           gaitsta         = ls_card-gait_sta
                           gaitabn        = ls_card-gait_abn
                           hninsp         = ls_card-hn_insp
                           hnmove          = ls_card-hn_move
                           hnstability        = ls_card-hn_stability
                           hnmuscle         = ls_card-hn_muscle
                           srpinsp         = ls_card-srp_insp
                           srpmove         = ls_card-srp_move
                           srpstability        = ls_card-srp_stability
                           srpmuscle       = ls_card-srp_muscle
                           rueinsp        = ls_card-rue_insp
                           ruemove         = ls_card-rue_move
                           ruestability       = ls_card-rue_stability
                           ruemuscle         = ls_card-rue_muscle
                           lueinsp        = ls_card-lue_insp
                           luemove        = ls_card-lue_move
                           luestability        = ls_card-lue_stability
                           luemuscle        = ls_card-lue_muscle
                           rleinsp        = ls_card-rle_insp
                           rlemove        = ls_card-rle_move
                           rlestability       = ls_card-rle_stability
                           rlemuscle           = ls_card-rle_muscle
                           lleinsp       = ls_card-lle_insp
                           llemove       = ls_card-lle_move
                           llestability        = ls_card-lle_stability
                           llemuscle       = ls_card-lle_muscle
                           musabn        = ls_card-mus_abn
                           pfdiagnosis        = ls_card-pf_diagnosis
                           treatinves        = ls_card-treat_inves
                           hosrequir       = ls_card-hos_requir
                           hosstay      = ls_card-hos_stay
                           treatmain        = ls_card-treat_main
                           zdate        = ls_card-zdate
                           ztime          = ls_card-ztime
                           remarks             = ls_card-remarks
                           ifother             = ls_card-ifother
                           followdate       = ls_card-followdate


                       %control  = VALUE #(
                            injhisttxt  = if_abap_behv=>mk-on
                           chiefcomp       = if_abap_behv=>mk-on
                           histprstill     = if_abap_behv=>mk-on
                           allergy         = if_abap_behv=>mk-on
                           painscrn        = if_abap_behv=>mk-on
                           painscore       = if_abap_behv=>mk-on
                           painmanage        = if_abap_behv=>mk-on
                           pastmedhist     = if_abap_behv=>mk-on
                           familyhist       = if_abap_behv=>mk-on
                           socialhist      = if_abap_behv=>mk-on
                           currmedi         = if_abap_behv=>mk-on

                           genapper         = if_abap_behv=>mk-on
                           skininsp        = if_abap_behv=>mk-on
                           skinhn          = if_abap_behv=>mk-on
                           skintrunk        = if_abap_behv=>mk-on
                           skinrue         = if_abap_behv=>mk-on
                           skinlue         = if_abap_behv=>mk-on
                           skinrle         = if_abap_behv=>mk-on
                           skinlle         = if_abap_behv=>mk-on
                           skinabn         = if_abap_behv=>mk-on
                           nptest          = if_abap_behv=>mk-on
                           nptendon        = if_abap_behv=>mk-on
                           npsensation           = if_abap_behv=>mk-on
                           nporientation     = if_abap_behv=>mk-on
                           npmood          = if_abap_behv=>mk-on
                           npabn          = if_abap_behv=>mk-on
                           lmpalp        = if_abap_behv=>mk-on
                           lmabn         = if_abap_behv=>mk-on
                           gaitsta       = if_abap_behv=>mk-on
                           gaitabn       = if_abap_behv=>mk-on
                           hninsp        = if_abap_behv=>mk-on
                           hnmove        = if_abap_behv=>mk-on
                           hnstability   = if_abap_behv=>mk-on
                           hnmuscle      = if_abap_behv=>mk-on
                           srpinsp       = if_abap_behv=>mk-on
                           srpmove       = if_abap_behv=>mk-on
                           srpstability  = if_abap_behv=>mk-on
                           srpmuscle     = if_abap_behv=>mk-on
                           rueinsp       = if_abap_behv=>mk-on
                           ruemove       = if_abap_behv=>mk-on
                           ruestability  = if_abap_behv=>mk-on
                           ruemuscle     = if_abap_behv=>mk-on
                           lueinsp      = if_abap_behv=>mk-on
                           luemove            = if_abap_behv=>mk-on
                           luestability       = if_abap_behv=>mk-on
                           luemuscle          = if_abap_behv=>mk-on
                           rleinsp            = if_abap_behv=>mk-on
                           rlemove            = if_abap_behv=>mk-on
                           rlestability       = if_abap_behv=>mk-on
                           rlemuscle          = if_abap_behv=>mk-on
                           lleinsp            = if_abap_behv=>mk-on
                           llemove            = if_abap_behv=>mk-on
                           llestability       = if_abap_behv=>mk-on
                           llemuscle          = if_abap_behv=>mk-on
                           musabn              = if_abap_behv=>mk-on
                           pfdiagnosis         = if_abap_behv=>mk-on
                           treatinves          = if_abap_behv=>mk-on
                           hosrequir           = if_abap_behv=>mk-on
                           hosstay             = if_abap_behv=>mk-on
                           treatmain           = if_abap_behv=>mk-on
                           zdate                = if_abap_behv=>mk-on
                           ztime                = if_abap_behv=>mk-on
                           remarks          = if_abap_behv=>mk-on
                           ifother          = if_abap_behv=>mk-on
                           followdate       = if_abap_behv=>mk-on

                            ) ) ).
*-----------------------------WORKING CODE -------------------------------------------*

        LOOP AT it_item INTO DATA(ls_item).
          READ TABLE lt_child INTO DATA(ls_child) WITH KEY opdbill = ls_item-opd_bill.

          ls_child-%is_draft  = '01'.

          ls_child-zuid      =                            wa_data-zuid.
          ls_child-opdbill   = wa_data-opdbill.
          ls_child-slno       = ls_item-slno.
          ls_child-medcinname = ls_item-medcinname.
          ls_child-route      = ls_item-route.
          ls_child-dosage     = ls_item-dosage.
          ls_child-value      = ls_item-value.
          ls_child-duration   = ls_item-duration.
          ls_child-zwhen      = ls_item-zwhen.
          ls_child-note       = ls_item-note.
          ls_child-medcinname = ls_item-medcinname.
          APPEND ls_child TO lt_child.

          CLEAR: ls_child,ls_item.
        ENDLOOP.



        " Assuming you already have wa_data (parent) and lt_child (table of child records)

        MODIFY ENTITIES OF zhims_i_presc_ortho  IN LOCAL MODE     ""zopd_i_cardio_thoracic
          ENTITY zhimsiprescortho                                                  ""zopd_i_cardio_thoracic
           CREATE BY   \_med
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





  ""ENDMETHOD.

*  METHOD mandatory_field_check.
*    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_presc_ortho.
*    DATA reported_patient LIKE LINE OF reported-zhimsiprescortho.
*    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
*    DATA(components_permission_request) = description_permission_request->get_components(  ).
*
*    LOOP AT components_permission_request INTO DATA(component_permission_request).
*      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
*    ENDLOOP.
*
*    " Get current field values
*    READ ENTITIES OF zhims_i_presc_ortho IN LOCAL MODE
*    ENTITY zhimsiprescortho
*      ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(entities).
*
*    LOOP AT entities INTO DATA(entity).
*
*      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_presc_ortho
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
*        IF ( permission_result-instances[ KEY entity opdbill = entity-opdbill zuid = entity-zuid  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
*             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
*             entity-(component_permission_request-name) IS INITIAL.
*
*          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhimsiprescortho.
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
*          APPEND reported_patient  TO reported-zhimsiprescortho.
*
*        ENDIF.
*      ENDLOOP.
*
*    ENDLOOP.
*  ENDMETHOD.

ENDCLASS.

CLASS lhc_dailynursing DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR dailynursing RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR dailynursing RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR dailynursing RESULT result.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION dailynursing~print_form RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR dailynursing~setpredefined_data.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_dailynursing IMPLEMENTATION.

  METHOD get_instance_features.
  TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DLY_NUR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zdly_i_nursing IN LOCAL MODE
    ENTITY dailynursing ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_daily).

      LOOP AT it_daily ASSIGNING FIELD-SYMBOL(<fs_daily>).

      APPEND VALUE #(
   %tky = <fs_daily>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_daily>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
      TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DLY_NUR'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD setpredefined_data.

    READ ENTITIES OF zdly_i_nursing IN LOCAL MODE
      ENTITY dailynursing ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(it_incidents).

    LOOP AT it_incidents ASSIGNING FIELD-SYMBOL(<fs_incident>).
      IF <fs_incident>-patientid IS NOT INITIAL.
        SELECT SINGLE patient_id, adm_id, full_name, zage, zgender, uhid, adm_under FROM zipd_adm
          WHERE patient_id = @<fs_incident>-patientid INTO @DATA(ls_incident).

        MODIFY ENTITIES OF zdly_i_nursing IN LOCAL MODE
        ENTITY dailynursing UPDATE FIELDS ( patientname age gender entrydate entrytime )
        WITH VALUE #( ( %key = <fs_incident>-%key
                        %is_draft = <fs_incident>-%is_draft
                        patientname = ls_incident-full_name
                        age = ls_incident-zage
                        gender = ls_incident-zgender
                        entrydate = sy-datum
                        entrytime = sy-timlo
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           gender          = if_abap_behv=>mk-on
                           entrydate = if_abap_behv=>mk-on
                           entrytime = if_abap_behv=>mk-on ) ) ) .

      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_xml,
             patientid       TYPE zdly_i_nursing-patientid,
             patientname     TYPE zdly_i_nursing-patientname,
             age             TYPE zdly_i_nursing-age,
             gender          TYPE zdly_i_nursing-gender,
             entrydate       TYPE zdly_i_nursing-entrydate,
             entrytime       TYPE zdly_i_nursing-entrytime,
             emstatem        TYPE zdly_i_nursing-emstatem,
             emstatee        TYPE zdly_i_nursing-emstatee,
             emstaten        TYPE zdly_i_nursing-emstaten,
             levelm          TYPE zdly_i_nursing-levelm,
             levele          TYPE zdly_i_nursing-levele,
             leveln          TYPE zdly_i_nursing-leveln,
             orientm         TYPE i,
             oriente         TYPE i,
             orientn         TYPE i,
             speechm         TYPE zdly_i_nursing-speechm,
             speeche         TYPE zdly_i_nursing-speeche,
             speechn         TYPE zdly_i_nursing-speechn,
             limbm           TYPE zdly_i_nursing-limbm,
             limbe           TYPE zdly_i_nursing-limbe,
             limbn           TYPE zdly_i_nursing-limbn,
             chestm          TYPE zdly_i_nursing-chestm,
             cheste          TYPE zdly_i_nursing-cheste,
             chestn          TYPE zdly_i_nursing-chestn,
             respiratorym    TYPE zdly_i_nursing-respiratorym,
             respiratorye    TYPE zdly_i_nursing-respiratorye,
             respiratoryn    TYPE zdly_i_nursing-respiratoryn,
             coughm          TYPE i,
             coughe          TYPE i,
             coughn          TYPE i,
             oxygenm         TYPE zdly_i_nursing-oxygenm,
             oxygene         TYPE zdly_i_nursing-oxygene,
             oxygenn         TYPE zdly_i_nursing-oxygenn,
             chestdrainm     TYPE zdly_i_nursing-chestdrainm,
             chestdraine     TYPE zdly_i_nursing-chestdraine,
             chestdrainn     TYPE zdly_i_nursing-chestdrainn,
             cardiom         TYPE zdly_i_nursing-cardiom,
             cardioe         TYPE zdly_i_nursing-cardioe,
             cardion         TYPE zdly_i_nursing-cardion,
             bpm             TYPE zdly_i_nursing-bpm,
             bpe             TYPE zdly_i_nursing-bpe,
             bpn             TYPE zdly_i_nursing-bpn,
             pulsem          TYPE zdly_i_nursing-pulsem,
             pulsee          TYPE zdly_i_nursing-pulsee,
             pulsen          TYPE zdly_i_nursing-pulsen,
             pacemekerm      TYPE zdly_i_nursing-pacemekerm,
             pacemekere      TYPE zdly_i_nursing-pacemekere,
             pacemekern      TYPE zdly_i_nursing-pacemekern,
             mouthm          TYPE zdly_i_nursing-mouthm,
             mouthe          TYPE zdly_i_nursing-mouthe,
             mouthn          TYPE zdly_i_nursing-mouthn,
             teethm          TYPE zdly_i_nursing-teethm,
             teethe          TYPE zdly_i_nursing-teethe,
             teethn          TYPE zdly_i_nursing-teethn,
             tonguem         TYPE zdly_i_nursing-tonguem,
             tonguee         TYPE zdly_i_nursing-tonguee,
             tonguen         TYPE zdly_i_nursing-tonguen,
             oralm           TYPE i,
             orale           TYPE i,
             oraln           TYPE i,
             abdomonalm      TYPE i,
             abdomonale      TYPE i,
             abdomonaln      TYPE i,
             nauseam         TYPE i,
             nauseae         TYPE i,
             nausean         TYPE i,
             vomitingm       TYPE i,
             vomitinge       TYPE i,
             vomitingn       TYPE i,
             nbmm            TYPE i,
             nbme            TYPE i,
             nbmn            TYPE i,
             nutritionm      TYPE zdly_i_nursing-nutritionm,
             nutritione      TYPE zdly_i_nursing-nutritione,
             nutritionn      TYPE zdly_i_nursing-nutritionn,
             bowelm          TYPE i,
             bowele          TYPE i,
             boweln          TYPE i,
             constim         TYPE i,
             constie         TYPE i,
             constin         TYPE i,
             diarrhm         TYPE i,
             diarrhe         TYPE i,
             diarrhn         TYPE i,
             melenam         TYPE i,
             melenae         TYPE i,
             melenan         TYPE i,
             genitourm       TYPE zdly_i_nursing-genitourm,
             genitoure       TYPE zdly_i_nursing-genitoure,
             genitourn       TYPE zdly_i_nursing-genitourn,
             urcolm          TYPE zdly_i_nursing-urcolm,
             urcole          TYPE zdly_i_nursing-urcole,
             urcoln          TYPE zdly_i_nursing-urcoln,
             sedimentm       TYPE i,
             sedimente       TYPE i,
             sedimentn       TYPE i,
             hematm          TYPE i,
             hemate          TYPE i,
             hematn          TYPE i,
             genitoretem     TYPE zdly_i_nursing-genitoretem,
             genitoretee     TYPE zdly_i_nursing-genitoretee,
             genitoreten     TYPE zdly_i_nursing-genitoreten,
             integumentarym  TYPE zdly_i_nursing-integumentarym,
             integumentarye  TYPE zdly_i_nursing-integumentarye,
             integumentaryn  TYPE zdly_i_nursing-integumentaryn,
             cyanosism       TYPE zdly_i_nursing-cyanosism,
             cyanosise       TYPE zdly_i_nursing-cyanosise,
             cyanosisn       TYPE zdly_i_nursing-cyanosisn,
             oedemam         TYPE i,
             oedemae         TYPE i,
             oedeman         TYPE i,
             icterusm        TYPE i,
             icteruse        TYPE i,
             icterusn        TYPE i,
             temperaturem    TYPE zdly_i_nursing-temperaturem,
             temperaturee    TYPE zdly_i_nursing-temperaturee,
             temperaturen    TYPE zdly_i_nursing-temperaturen,
             eyesnosem       TYPE zdly_i_nursing-eyesnosem,
             eyesnosee       TYPE zdly_i_nursing-eyesnosee,
             eyesnosen       TYPE zdly_i_nursing-eyesnosen,
             sleepm          TYPE zdly_i_nursing-sleepm,
             sleepe          TYPE zdly_i_nursing-sleepe,
             sleepn          TYPE zdly_i_nursing-sleepn,
             fallriskm       TYPE zdly_i_nursing-fallriskm,
             fallriske       TYPE zdly_i_nursing-fallriske,
             fallriskn       TYPE zdly_i_nursing-fallriskn,
             centralsitem    TYPE zdly_i_nursing-centralsitem,
             centralsitee    TYPE zdly_i_nursing-centralsitee,
             centralsiten    TYPE zdly_i_nursing-centralsiten,
             centralcondm    TYPE zdly_i_nursing-centralcondm,
             centralconde    TYPE zdly_i_nursing-centralconde,
             centralcondn    TYPE zdly_i_nursing-centralcondn,
             peripheralsitem TYPE zdly_i_nursing-peripheralsitem,
             peripheralsitee TYPE zdly_i_nursing-peripheralsitee,
             peripheralsiten TYPE zdly_i_nursing-peripheralsiten,
             peripheralcondm TYPE zdly_i_nursing-peripheralcondm,
             peripheralconde TYPE zdly_i_nursing-peripheralconde,
             peripheralcondn TYPE zdly_i_nursing-peripheralcondn,
             arterialsitem   TYPE zdly_i_nursing-arterialsitem,
             arterialsitee   TYPE zdly_i_nursing-arterialsitee,
             arterialsiten   TYPE zdly_i_nursing-arterialsiten,
             arterialcondm   TYPE zdly_i_nursing-arterialcondm,
             arterialconde   TYPE zdly_i_nursing-arterialconde,
             arterialcondn   TYPE zdly_i_nursing-arterialcondn,
             anyothersitem   TYPE zdly_i_nursing-anyothersitem,
             anyothersitee   TYPE zdly_i_nursing-anyothersitee,
             anyothersiten   TYPE zdly_i_nursing-anyothersiten,
             anyothercondm   TYPE zdly_i_nursing-anyothercondm,
             anyotherconde   TYPE zdly_i_nursing-anyotherconde,
             anyothercondn   TYPE zdly_i_nursing-anyothercondn,
             incisionalm     TYPE i,
             incisionale     TYPE i,
             incisionaln     TYPE i,
             healthym        TYPE i,
             healthye        TYPE i,
             healthyn        TYPE i,
             oozingm         TYPE i,
             oozinge         TYPE i,
             oozingn         TYPE i,
             dressingm       TYPE i,
             dressinge       TYPE i,
             dressingn       TYPE i,
             bleedingm       TYPE i,
             bleedinge       TYPE i,
             bleedingn       TYPE i,
             vagdischargem   TYPE i,
             vagdischargee   TYPE i,
             vagdischargen   TYPE i,
             heightm         TYPE i,
             heighte         TYPE i,
             heightn         TYPE i,
             fetalmovm       TYPE i,
             fetalmove       TYPE i,
             fetalmovn       TYPE i,
             fhsm            TYPE i,
             fhse            TYPE i,
             fhsn            TYPE i,
             dribblingm      TYPE i,
             dribblinge      TYPE i,
             dribblingn      TYPE i,
             abpainm         TYPE i,
             abpaine         TYPE i,
             abpainn         TYPE i,
             contractionm    TYPE i,
             contractione    TYPE i,
             contractionn    TYPE i,

           END OF st_xml,

           BEGIN OF ty_form_body,
             form_name   TYPE c LENGTH 30,
             description TYPE c LENGTH 280,
             note        TYPE c LENGTH 30,
           END OF ty_form_body,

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
           END OF ty_template_body.

    DATA: lt_xml TYPE STANDARD TABLE OF st_xml,
          wa_xml TYPE st_xml.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.


    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).


    "Read the data
    READ ENTITIES OF zdly_i_nursing IN LOCAL MODE
    ENTITY dailynursing ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_patient).

    "loop over patient to get the rows from fluid entries
    LOOP AT it_patient ASSIGNING FIELD-SYMBOL(<fs_patient>).

      "begin of mapping
      wa_xml-patientid = <fs_patient>-patientid.
      wa_xml-patientname = <fs_patient>-patientname.
      wa_xml-age = <fs_patient>-age.
      wa_xml-gender = <fs_patient>-gender.
      wa_xml-entrydate = <fs_patient>-entrydate.
      wa_xml-entrytime = <fs_patient>-entrytime.
      wa_xml-emstatem = <fs_patient>-emstatem.
      wa_xml-emstatee = <fs_patient>-emstatee.
      wa_xml-emstaten = <fs_patient>-emstaten.
      wa_xml-levelm = <fs_patient>-levelm.
      wa_xml-levele = <fs_patient>-levele.
      wa_xml-leveln = <fs_patient>-leveln.
      wa_xml-orientm = COND #(  WHEN <fs_patient>-orientm EQ 'YES' THEN 1 ).
      wa_xml-oriente = COND #( WHEN <fs_patient>-oriente EQ 'YES' THEN 1 ) .
      wa_xml-orientn = COND #( WHEN <fs_patient>-orientn EQ 'YES' THEN 1 ) .
      wa_xml-speechm = <fs_patient>-speechm.
      wa_xml-speeche = <fs_patient>-speeche.
      wa_xml-speechn = <fs_patient>-speechn.
      wa_xml-limbm = <fs_patient>-limbm.
      wa_xml-limbe = <fs_patient>-limbe.
      wa_xml-limbn = <fs_patient>-limbn.
      wa_xml-chestm = <fs_patient>-chestm.
      wa_xml-cheste = <fs_patient>-cheste.
      wa_xml-chestn = <fs_patient>-chestn.
      wa_xml-respiratorym = <fs_patient>-respiratorym.
      wa_xml-respiratorye = <fs_patient>-respiratorye.
      wa_xml-respiratoryn = <fs_patient>-respiratoryn.
      wa_xml-coughm = COND #( WHEN <fs_patient>-coughm EQ 'YES' THEN 1 ).
      wa_xml-coughe = COND #( WHEN <fs_patient>-coughe EQ 'YES' THEN 1 ).
      wa_xml-coughn = COND #( WHEN <fs_patient>-coughn EQ 'YES' THEN 1 ).
      wa_xml-oxygenm = <fs_patient>-oxygenm.
      wa_xml-oxygene = <fs_patient>-oxygene.
      wa_xml-oxygenn = <fs_patient>-oxygenn.
      wa_xml-chestdrainm = <fs_patient>-chestdrainm.
      wa_xml-chestdraine = <fs_patient>-chestdraine.
      wa_xml-chestdrainn = <fs_patient>-chestdrainn.
      wa_xml-cardiom = <fs_patient>-cardiom.
      wa_xml-cardioe = <fs_patient>-cardioe.
      wa_xml-cardion = <fs_patient>-cardion.
      wa_xml-bpm = <fs_patient>-bpm.
      wa_xml-bpe = <fs_patient>-bpe.
      wa_xml-bpn = <fs_patient>-bpn.
      wa_xml-pulsem = <fs_patient>-pulsem.
      wa_xml-pulsee = <fs_patient>-pulsee.
      wa_xml-pulsen = <fs_patient>-pulsen.
      wa_xml-pacemekerm = <fs_patient>-pacemekerm.
      wa_xml-pacemekere = <fs_patient>-pacemekere.
      wa_xml-pacemekern = <fs_patient>-pacemekern.
      wa_xml-mouthm = <fs_patient>-mouthm.
      wa_xml-mouthe = <fs_patient>-mouthe.
      wa_xml-mouthn = <fs_patient>-mouthn.
      wa_xml-teethm = <fs_patient>-teethm.
      wa_xml-teethe = <fs_patient>-teethe.
      wa_xml-teethn = <fs_patient>-teethn.
      wa_xml-tonguem = <fs_patient>-tonguem.
      wa_xml-tonguee = <fs_patient>-tonguee.
      wa_xml-tonguen = <fs_patient>-tonguen.
      wa_xml-oralm = COND #( WHEN <fs_patient>-oralm EQ 'YES' THEN 1 ).
      wa_xml-orale = COND #( WHEN <fs_patient>-orale EQ 'YES' THEN 1 ).
      wa_xml-oraln = COND #( WHEN <fs_patient>-oraln EQ 'YES' THEN 1 ).
      wa_xml-abdomonalm = COND #( WHEN <fs_patient>-abdomonalm EQ 'YES' THEN 1 ).
      wa_xml-abdomonale = COND #( WHEN <fs_patient>-abdomonale EQ 'YES' THEN 1 ).
      wa_xml-abdomonaln = COND #( WHEN <fs_patient>-abdomonaln EQ 'YES' THEN 1 ).
      wa_xml-nauseam = COND #( WHEN <fs_patient>-nauseam EQ 'YES' THEN 1 ).
      wa_xml-nauseae = COND #( WHEN <fs_patient>-nauseae EQ 'YES' THEN 1 ).
      wa_xml-nausean = COND #( WHEN <fs_patient>-nausean EQ 'YES' THEN 1 ).
      wa_xml-vomitingm = COND #( WHEN <fs_patient>-vomitingm EQ 'YES' THEN 1 ).
      wa_xml-vomitinge = COND #( WHEN <fs_patient>-vomitinge EQ 'YES' THEN 1 ).
      wa_xml-vomitingn = COND #( WHEN <fs_patient>-vomitingn EQ 'YES' THEN 1 ).
      wa_xml-nbmm = COND #( WHEN <fs_patient>-nbmm EQ 'YES' THEN 1 ).
      wa_xml-nbme = COND #( WHEN <fs_patient>-nbme EQ 'YES' THEN 1 ).
      wa_xml-nbmn = COND #( WHEN <fs_patient>-nbmn EQ 'YES' THEN 1 ).
      wa_xml-nutritionm = <fs_patient>-nutritionm.
      wa_xml-nutritione = <fs_patient>-nutritione.
      wa_xml-nutritionn = <fs_patient>-nutritionn.
      wa_xml-bowelm = COND #( WHEN <fs_patient>-bowelm EQ 'YES' THEN 1 ).
      wa_xml-bowele = COND #( WHEN <fs_patient>-bowele EQ 'YES' THEN 1 ).
      wa_xml-boweln = COND #( WHEN <fs_patient>-boweln EQ 'YES' THEN 1 ).
      wa_xml-constim = COND #( WHEN <fs_patient>-constim EQ 'YES' THEN 1 ).
      wa_xml-constie = COND #( WHEN <fs_patient>-constie EQ 'YES' THEN 1 ).
      wa_xml-constin = COND #( WHEN <fs_patient>-constin EQ 'YES' THEN 1 ).
      wa_xml-diarrhm = COND #( WHEN <fs_patient>-diarrhm EQ 'YES' THEN 1 ).
      wa_xml-diarrhe = COND #( WHEN <fs_patient>-diarrhe EQ 'YES' THEN 1 ).
      wa_xml-diarrhn = COND #( WHEN <fs_patient>-diarrhn EQ 'YES' THEN 1 ).
      wa_xml-melenam = COND #( WHEN <fs_patient>-melenam EQ 'YES' THEN 1 ).
      wa_xml-melenae = COND #( WHEN <fs_patient>-melenae EQ 'YES' THEN 1 ).
      wa_xml-melenan = COND #( WHEN <fs_patient>-melenan EQ 'YES' THEN 1 ).
      wa_xml-genitourm = <fs_patient>-genitourm.
      wa_xml-genitoure = <fs_patient>-genitoure.
      wa_xml-genitourn = <fs_patient>-genitourn.
      wa_xml-urcolm = <fs_patient>-urcolm.
      wa_xml-urcole = <fs_patient>-urcole.
      wa_xml-urcoln = <fs_patient>-urcoln.
      wa_xml-sedimentm = COND #( WHEN <fs_patient>-sedimentm EQ 'YES' THEN 1 ).
      wa_xml-sedimente = COND #( WHEN <fs_patient>-sedimente EQ 'YES' THEN 1 ).
      wa_xml-sedimentn = COND #( WHEN <fs_patient>-sedimentn EQ 'YES' THEN 1 ).
      wa_xml-hematm = COND #( WHEN <fs_patient>-hematm EQ 'YES' THEN 1 ).
      wa_xml-hemate = COND #( WHEN <fs_patient>-hemate EQ 'YES' THEN 1 ).
      wa_xml-hematn = COND #( WHEN <fs_patient>-hematn EQ 'YES' THEN 1 ).
      wa_xml-genitoretem = <fs_patient>-genitoretem.
      wa_xml-genitoretee = <fs_patient>-genitoretee.
      wa_xml-genitoreten = <fs_patient>-genitoreten.
      wa_xml-integumentarym = <fs_patient>-integumentarym.
      wa_xml-integumentarye = <fs_patient>-integumentarye.
      wa_xml-integumentaryn = <fs_patient>-integumentaryn.
      wa_xml-cyanosism = <fs_patient>-cyanosism.
      wa_xml-cyanosise = <fs_patient>-cyanosise.
      wa_xml-cyanosisn = <fs_patient>-cyanosisn.
      wa_xml-oedemam = COND #( WHEN <fs_patient>-oedemam EQ 'YES' THEN 1 ).
      wa_xml-oedemae = COND #( WHEN <fs_patient>-oedemae EQ 'YES' THEN 1 ).
      wa_xml-oedeman = COND #( WHEN <fs_patient>-oedeman EQ 'YES' THEN 1 ).
      wa_xml-icterusm = COND #( WHEN <fs_patient>-icterusm EQ 'YES' THEN 1 ).
      wa_xml-icteruse = COND #( WHEN <fs_patient>-icteruse EQ 'YES' THEN 1 ).
      wa_xml-icterusn = COND #( WHEN <fs_patient>-icterusn EQ 'YES' THEN 1 ).
      wa_xml-temperaturem = <fs_patient>-temperaturem.
      wa_xml-temperaturee = <fs_patient>-temperaturee.
      wa_xml-temperaturen = <fs_patient>-temperaturen.
      wa_xml-eyesnosem = <fs_patient>-eyesnosem.
      wa_xml-eyesnosee = <fs_patient>-eyesnosee.
      wa_xml-eyesnosen = <fs_patient>-eyesnosen.
      wa_xml-sleepm = <fs_patient>-sleepm.
      wa_xml-sleepe = <fs_patient>-sleepe.
      wa_xml-sleepn = <fs_patient>-sleepn.
      wa_xml-fallriskm = <fs_patient>-fallriskm.
      wa_xml-fallriske = <fs_patient>-fallriske.
      wa_xml-fallriskn = <fs_patient>-fallriskn.
      wa_xml-centralsitem = <fs_patient>-centralsitem.
      wa_xml-centralsitee = <fs_patient>-centralsitee.
      wa_xml-centralsiten = <fs_patient>-centralsiten.
      wa_xml-centralcondm = <fs_patient>-centralcondm.
      wa_xml-centralconde = <fs_patient>-centralconde.
      wa_xml-centralcondn = <fs_patient>-centralcondn.
      wa_xml-peripheralsitem = <fs_patient>-peripheralsitem.
      wa_xml-peripheralsitee = <fs_patient>-peripheralsitee.
      wa_xml-peripheralsiten = <fs_patient>-peripheralsiten.
      wa_xml-peripheralcondm = <fs_patient>-peripheralcondm.
      wa_xml-peripheralconde = <fs_patient>-peripheralconde.
      wa_xml-peripheralcondn = <fs_patient>-peripheralcondn.
      wa_xml-arterialsitem = <fs_patient>-arterialsitem.
      wa_xml-arterialsitee = <fs_patient>-arterialsitee.
      wa_xml-arterialsiten = <fs_patient>-arterialsiten.
      wa_xml-arterialcondm = <fs_patient>-arterialcondm.
      wa_xml-arterialconde = <fs_patient>-arterialconde.
      wa_xml-arterialcondn = <fs_patient>-arterialcondn.
      wa_xml-anyothersitem = <fs_patient>-anyothersitem.
      wa_xml-anyothersitee = <fs_patient>-anyothersitee.
      wa_xml-anyothersiten = <fs_patient>-anyothersiten.
      wa_xml-anyothercondm = <fs_patient>-anyothercondm.
      wa_xml-anyotherconde = <fs_patient>-anyotherconde.
      wa_xml-anyothercondn = <fs_patient>-anyothercondn.
      wa_xml-incisionalm = COND #( WHEN <fs_patient>-incisionalm EQ 'YES' THEN 1 ).
      wa_xml-incisionale = COND #( WHEN <fs_patient>-incisionale EQ 'YES' THEN 1 ).
      wa_xml-incisionaln = COND #( WHEN <fs_patient>-incisionaln EQ 'YES' THEN 1 ).
      wa_xml-healthym = COND #( WHEN <fs_patient>-healthym EQ 'YES' THEN 1 ).
      wa_xml-healthye = COND #( WHEN <fs_patient>-healthye EQ 'YES' THEN 1 ).
      wa_xml-healthyn = COND #( WHEN <fs_patient>-healthyn EQ 'YES' THEN 1 ).
      wa_xml-oozingm = COND #( WHEN <fs_patient>-oozingm EQ 'YES' THEN 1 ).
      wa_xml-oozinge = COND #( WHEN <fs_patient>-oozinge EQ 'YES' THEN 1 ).
      wa_xml-oozingn = COND #( WHEN <fs_patient>-oozingn EQ 'YES' THEN 1 ).
      wa_xml-dressingm = COND #( WHEN <fs_patient>-dressingm EQ 'YES' THEN 1 ).
      wa_xml-dressinge = COND #( WHEN <fs_patient>-dressinge EQ 'YES' THEN 1 ).
      wa_xml-dressingn = COND #( WHEN <fs_patient>-dressingn EQ 'YES' THEN 1 ).
      wa_xml-bleedingm = COND #( WHEN <fs_patient>-bleedingm EQ 'YES' THEN 1 ).
      wa_xml-bleedinge = COND #( WHEN <fs_patient>-bleedinge EQ 'YES' THEN 1 ).
      wa_xml-bleedingn = COND #( WHEN <fs_patient>-bleedingn EQ 'YES' THEN 1 ).
      wa_xml-vagdischargem = COND #( WHEN <fs_patient>-vagdischargem EQ 'YES' THEN 1 ).
      wa_xml-vagdischargee = COND #( WHEN <fs_patient>-vagdischargee EQ 'YES' THEN 1 ).
      wa_xml-vagdischargen = COND #( WHEN <fs_patient>-vagdischargen EQ 'YES' THEN 1 ).
      wa_xml-heightm = COND #( WHEN <fs_patient>-heightm EQ 'YES' THEN 1 ).
      wa_xml-heighte = COND #( WHEN <fs_patient>-heighte EQ 'YES' THEN 1 ).
      wa_xml-heightn = COND #( WHEN <fs_patient>-heightn EQ 'YES' THEN 1 ).
      wa_xml-fetalmovm = COND #( WHEN <fs_patient>-fetalmovm EQ 'YES' THEN 1 ).
      wa_xml-fetalmove = COND #( WHEN <fs_patient>-fetalmove EQ 'YES' THEN 1 ).
      wa_xml-fetalmovn = COND #( WHEN <fs_patient>-fetalmovn EQ 'YES' THEN 1 ).
      wa_xml-fhsm = COND #( WHEN <fs_patient>-fhsm EQ 'YES' THEN 1 ).
      wa_xml-fhse = COND #( WHEN <fs_patient>-fhse EQ 'YES' THEN 1 ).
      wa_xml-fhsn = COND #( WHEN <fs_patient>-fhsn EQ 'YES' THEN 1 ).
      wa_xml-dribblingm = COND #( WHEN <fs_patient>-dribblingm EQ 'YES' THEN 1 ).
      wa_xml-dribblinge = COND #( WHEN <fs_patient>-dribblinge EQ 'YES' THEN 1 ).
      wa_xml-dribblingn = COND #( WHEN <fs_patient>-dribblingn EQ 'YES' THEN 1 ).
      wa_xml-abpainm = COND #( WHEN <fs_patient>-abpainm EQ 'YES' THEN 1 ).
      wa_xml-abpaine = COND #( WHEN <fs_patient>-abpaine EQ 'YES' THEN 1 ).
      wa_xml-abpainn = COND #( WHEN <fs_patient>-abpainn EQ 'YES' THEN 1 ).
      wa_xml-contractionm = COND #( WHEN <fs_patient>-contractionm EQ 'YES' THEN 1 ).
      wa_xml-contractione = COND #( WHEN <fs_patient>-contractione EQ 'YES' THEN 1 ).
      wa_xml-contractionn = COND #( WHEN <fs_patient>-contractionn EQ 'YES' THEN 1 ).
      "end of mapping


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_dly_nursing SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZDAILY_NURSING' ).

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
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZDAILY_NURSING/templates/ZDAILY_NURSING' ).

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

      <fs_patient>-attachment = lv_pdf.
      <fs_patient>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Daily_Nursing_Assesment' <fs_patient>-patientid '_' <fs_patient>-entrydate  '.PDF' INTO <fs_patient>-filename.

      MODIFY ENTITIES OF zdly_i_nursing IN LOCAL MODE
      ENTITY dailynursing
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_patient )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zdly_i_nursing IN LOCAL MODE
      ENTITY dailynursing
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).


    ENDLOOP.  "loop over it_patient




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

ENDCLASS.

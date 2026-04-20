CLASS zcl_finalbillhead DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_FINALBILLHEAD IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lt_tab TYPE TABLE OF zfinalbillhead.

    lt_tab = VALUE #(
    ( matnr = '32' matdesc =   'CEFOXITIN SCREEN'    subbillhead =   'MICROBIOLOGY'    billhead =  'INVESTIGATIONS'  mtart = 'ZSER' )
    ( matnr = '33'    matdesc =   'CARDIAC MONITORING (24 HRS.)'                subbillhead =   'CARDIOLOGY TEST PKG'                  billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '35'    matdesc =   'MALARIA ANTIGEN - FALCIPARUM'                subbillhead =   'HAEMATOLOGY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '31'    matdesc =   'ACTIVATED PARTIAL PROTHOMBIN TIME (APTT)'    subbillhead =   'HAEMATOLOGY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '21'    matdesc =   'DOCTOR CONSULTANCY FEES'                     subbillhead =   'DOCTOR FEES'                     billhead =  'DOCTOR FEES'    mtart = 'ZINV' )
    ( matnr = '42'    matdesc =   'CYTOGENETIC MULTIPLE MYELOMA'                subbillhead =   'CLINICAL CHEMISTRY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '51'    matdesc =   'LIPID PROFILE'                               subbillhead =   'PATHOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '58'    matdesc =   'LIVER FUNCTION TEST'                         subbillhead =   '3 WAY '                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '62'    matdesc =   'CBC (COMPLETE BLOOD COUNT)'                  subbillhead =   'PATHOLOGY TEST PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '63'    matdesc =   'SGPT / ALT (ALANINE AMINOTRANSFERASE)'       subbillhead =   'PATHOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '64'    matdesc =   'PAROXYSMAL NOCTURNAL HEMOGLOBINURIA(PNH)'    subbillhead =   'N/A'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '65'    matdesc =   'MALARIA ANTIGEN - FALCIPARUM'               subbillhead =   'HAEMATOLOGY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '52'    matdesc =   'BILIRUBIN (DIRECT)'               subbillhead =   'PATHOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '53'    matdesc =   'CREATININE [24 HRS URINE]'               subbillhead =   'CLINICAL CHEMISTRY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '54'    matdesc =   'CALCIUM [24 HR URINE]'               subbillhead =   'PATHOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '55'    matdesc =   'CARDIAC CT SCAN'               subbillhead =   'RADIOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '56'    matdesc =   'CHOLESTEROL - HDL'               subbillhead =   'CLINICAL CHEMISTRY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '57'    matdesc =   'VITAMIN D (25-HYDROXY)'               subbillhead =   'CLINICAL CHEMISTRY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '59'    matdesc =   'UREA [24 HRS URINE]'               subbillhead =   'CLINICAL CHEMISTRY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '60'    matdesc =   'SGOT/ AST (ASPARTATE AMINOTRANSFERASE)  '    subbillhead =   'PATHOLOGY SRV PKG'                    billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '66'    matdesc =   'ICU LEVEL 1 BED'                             subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '67'    matdesc =   'ICU LEVEL 1(B) BED'                          subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '68'    matdesc =   'ICU BURN UNIT BED'                           subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '69'    matdesc =   'ICU ISOLATION RM BED '                       subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '73'    matdesc =   'CRADLE-4'                                    subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '70'    matdesc =   'CRADLE-1'                                    subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '71'    matdesc =   'CRADLE-2'                                    subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '72'    matdesc =   'CRADLE-3'                                    subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '34'    matdesc =   'DENGUE ANTIGEN (NS1)'                       subbillhead =   'RADIOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '61'    matdesc =   'ABDOMEN WITH CONTRAST (MRI)'    subbillhead =   'RADIOLOGY SRV PKG'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '81'    matdesc =   'MESH REPAIR OF INCISIONAL HERNIA WITH AB'    subbillhead =   'IPD PACKAGES '                     billhead =  'IPD PACKAGES'    mtart = 'ZPAT' )
    ( matnr = '82'    matdesc =   'MVR + TV REPAIR'    subbillhead =   'IPD PACKAGES '                     billhead =  'IPD PACKAGES'    mtart = 'ZPAT' )
    ( matnr = '84'    matdesc =   'NASAL + ENDOSCOPY'    subbillhead =   'OTHER CHARGES'                     billhead =  'OTHER CHARGES'    mtart = 'ZPAT' )
    ( matnr = '85'    matdesc =   'LOW END FISTULECTOMY OIL'    subbillhead =   'IPD PACKAGES '                     billhead =  'IPD PACKAGES'    mtart = 'ZPAT' )
    ( matnr = '38'    matdesc =   'E.T.TUBE 8(ROMSON)'    subbillhead =   'PHARMACY'                     billhead =  'PHARMACY'    mtart = 'ZPHA' )
    ( matnr = '36'    matdesc =   'A TO Z            '    subbillhead =   'PHARMACY'                     billhead =  'PHARMACY'    mtart = 'ZPHA' )
    ( matnr = '93'    matdesc =   'CALAVAM 625       '    subbillhead =   'PHARMACY'                     billhead =  'PHARMACY'    mtart = 'ZPHA' )
    ( matnr = '22'    matdesc =   'ADALENE NANO GEL  '    subbillhead =   'PHARMACY'                     billhead =  'PHARMACY'    mtart = 'ZPHA' )
    ( matnr = '94'    matdesc =   '3 WAY 10CM EXT    '    subbillhead =   'PHARMACY'                     billhead =  'PHARMACY'    mtart = 'ZPHA' )
    ( matnr = '96'    matdesc =   'IPD PACKAGES      '    subbillhead =   'IPD PACKAGES '                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '97'    matdesc =   '737_INTERNAL URETHROTOMY                '    subbillhead =   'IPD PACKAGES '                     billhead =  'IPD PACKAGES'    mtart = 'ZPAT' )
    ( matnr = '98'    matdesc =   '741-OPER INCONTIN URINE PELVIC FLR REPAR'    subbillhead =   'IPD PACKAGES '                     billhead =  'IPD PACKAGES'    mtart = 'ZPAT' )
    ( matnr = '99'    matdesc =   'ICU                                     '    subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '100'   matdesc =   'GENERAL                                 '    subbillhead =   'BED'                     billhead =  'BED CHARGES'    mtart = 'ZBED' )
    ( matnr = '101'   matdesc =   'DOCTOR CHARGES FOR IPD                  '    subbillhead =   'DOCTOR FEES'                     billhead =  'DOCTOR FEES'    mtart = 'ZINV' )
    ( matnr = '102'   matdesc =   'DOCTOR FEES FOR OPD                     '    subbillhead =   'DOCTOR FEES'                     billhead =  'DOCTOR FEES'    mtart = 'ZINV' )
    ( matnr = '103'   matdesc =   'LIVER FUNCTIONAL TEST                   '    subbillhead =   '3 WAY'                     billhead =  'INVESTIGATIONS'    mtart = 'ZSER' )
    ( matnr = '104'   matdesc =   'XRAY                                    '    subbillhead =   'ABDOMINAL MOBS WITH X-RAY LINE(DMPL)'   billhead =  'INVESTIGATIONS'   mtart = 'ZSER' )
    ( matnr = '105'   matdesc =   'ACITROM 3 MG                            '    subbillhead =   'PHARMACY'                           billhead =  'PHARMACY'   mtart = 'ZPHA' )
    ( matnr = '107'   matdesc =   'TONACT TG 20                            '    subbillhead =   'PHARMACY'                           billhead =  'PHARMACY'   mtart = 'ZPHA' )
    ( matnr = '109'   matdesc =   'LASER CHARGE                            '    subbillhead =   'OT CHARGES'                           billhead =  'OT CHARGES'   mtart = 'ZOT'   )
    ( matnr = '15'    matdesc =   'CALPOL 650GM                            '    subbillhead =   'PHARMACY'                           billhead =  'PHARMACY'   mtart = 'ZPHA'  )
    ( matnr = '122'   matdesc =   'GENERAL WARD BED TYPE                   '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '123'   matdesc =   'DAY CARE BED TYPE                       '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '124'   matdesc =   'SEMI-PRIVATE ROOM BED TYPE              '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '125'   matdesc =   'EXECUTIVE WARD BED TYPE                 '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '126'   matdesc =   'DELUXE BED TYPE                         '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '127'   matdesc =   'PRIVATE ROOM BED TYPE                   '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '128'   matdesc =   'SUITE ROOM BED TYPE                     '    subbillhead =   'BED'                           billhead =  'BED CHARGES'   mtart = 'ZBED'  )
    ( matnr = '37'    matdesc =   'A TO Z GOLD                             '    subbillhead =   'PHARMACY'                           billhead =  'PHARMACY'   mtart = 'ZPHA'  )
    ).
    LOOP AT lt_tab ASSIGNING FIELD-SYMBOL(<fs_tab>).
      CONDENSE <fs_tab>-matdesc .
      CONDENSE <fs_tab>-billhead .
      CONDENSE <fs_tab>-subbillhead  .
    ENDLOOP.

    MODIFY zfinalbillhead FROM TABLE @lt_tab.
    COMMIT WORK.
    out->write( 'DONE' ).
  ENDMETHOD.
ENDCLASS.

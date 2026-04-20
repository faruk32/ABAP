CLASS zcl_opd_cs_gen DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
      INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_OPD_CS_GEN IMPLEMENTATION.


METHOD if_oo_adt_classrun~main.
*    DATA: it_tab TYPE TABLE of zopd_cs,
*          wa_tab TYPE zopd_cs. "
*
*          wa_tab-client = sy-mandt.
*          wa_tab-zdoctorid = '1234567892'.
*          wa_tab-zdoctorname = 'Mr.Md Rajib Shaikh'.
*          wa_tab-zvalidfrom = '20240701'.
*          wa_tab-zvalidto = '20240723'.
*          wa_tab-zclinictype = 'test'.
*          wa_tab-zday = 23.
*          wa_tab-ztimefromhour = 12.
*          wa_tab-ztimefrommin = 30.
*          wa_tab-ztimetohour = 13.
*          wa_tab-ztimetomin = 30.
*          wa_tab-zscheduleweek = 22.
*          wa_tab-zmaxallowbooking = 3.
*
*
*          APPEND wa_tab to it_tab.
*
*
*    "insert travel demo data
*    INSERT ZOPD_CS  FROM TABLE @it_tab.
*    COMMIT WORK.
*    out->write( |'Data inserted successfully!' | ).
  ENDMETHOD.
ENDCLASS.

CLASS zcl_tf_ipd_fbill_list4 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION ztf_fbill_list_iv.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_IPD_FBILL_LIST4 IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                     LANGUAGE SQLSCRIPT
                     OPTIONS  READ-ONLY
                     USING zipd_fbill_hdr zipd_adm
                     zfbill_iv_bedtype.

    declare lt_all_fbill_bed_days table (
        client       nvarchar(3),
        patientId    nvarchar(10),
        admno        nvarchar(10),
        fbillno      nvarchar(10),
        fbilldt      nvarchar( 8 ),
        patientname  nvarchar(120),
        payer        nvarchar(120),
        payerCat     nvarchar(10),
        status       nvarchar(20),
        icu          decimal( 4 ),
        daycare      decimal( 4 ),
        icubcharge   decimal( 4 ),
        icuisorm     decimal( 4 ),
        isoicurm     decimal( 4 ),
        rgeneral     decimal( 4 ),
        rexec        decimal( 4 ),
        rdouble      decimal( 4 ),
        singel       decimal( 4 ),
        pvtisorm     decimal( 4 ),
        isoward      decimal( 4 ),
        icuward      decimal( 4 ),
        hduward      decimal( 4 ),
        generalward  decimal( 4 ),
        angio1       decimal( 4 ),
        privateroom  decimal( 4 ),
        semipriroom  decimal( 4 ),
        gyne         decimal( 4 ),
        pediaICU     decimal( 4 ),
        paediaWard   decimal( 4 ),
        icuLv1       decimal( 4 ),
        icuLv3       decimal( 4 ),
        iciburn      decimal( 4 ),
        icuLv2       decimal( 4 ),
        neonatal     decimal( 4 ),
        suiteroom    decimal( 4 ),
        wardiso      decimal( 4 )
    );

    INSERT INTO :lt_all_fbill_bed_days
      SELECT DISTINCT
            fbill.client        as client,
            fbill.patient_id     as patientId,
            fbill.adm_id as admno,
            fbill.ipd_bill as fbillno,
            fbill.zdate as fbilldt,
            fbill.patname as patientname,

            ( select distinct payeruhid from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id )    as payer,
            ( select distinct payer     from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id  )    as payerCat,

            fbill.status as status,
            cast( case when upper(bed.Bedtype) = 'BABY CRIB BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icu,

               cast( case when upper(bed.Bedtype) = 'DAY CARE BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as daycare,

               cast( case when upper(bed.Bedtype) = 'ICU BED CHARGES'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icubcharge,

               cast( case when upper(bed.Bedtype) = 'ICU ISOLATION ROOM BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icuisorm,

               cast( case when upper(bed.Bedtype) = 'ISOLATION ICU ROOM BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as isoicurm,

               cast( case when upper(bed.Bedtype) = 'ITU WARD BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as rgeneral,

               cast( case when upper(bed.Bedtype) = 'NEURO ICU'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as rexec,

               cast( case when upper(bed.Bedtype) = 'NICU ISOLATION BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as rdouble,

               cast( case when upper(bed.Bedtype) = 'ISOLATION WARD BED CHARGES'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as singel,

               cast( case when upper(bed.Bedtype) = 'PVT ISOLATION RM BED'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as pvtisorm,

               cast( case when upper(bed.Bedtype) = 'ICU PD W.VENTILATION BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as isoward,

            cast( case when upper(bed.Bedtype) = 'ICU WARD BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icuward,

               cast( case when upper( bed.Bedtype ) = 'HDU WARD BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 )) as hduward,

               cast( case WHEN upper( bed.Bedtype ) = 'GENERAL WARD BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as generalward,

               cast( case when upper( bed.Bedtype ) = 'ANGIO 1'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as angio1,

               cast( case when upper( bed.Bedtype ) = 'PRIVATE ROOM BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as privateroom,

               cast( case when upper( bed.Bedtype ) = 'SEMI-PRIVATE ROOM BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as semipriroom,

               cast( case when upper( bed.Bedtype ) = 'GYNE & OBSTETRICS WARD BED'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as gyne,

               cast( case when upper( bed.Bedtype ) = 'PEDIATRIC ICU'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as pediaICU,

               cast( case when upper( bed.Bedtype ) = 'PAEDIATRIC WARD BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as paediaWard,

               cast( case when upper( bed.Bedtype ) = 'ICU LEVEL 1 BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icuLv1,

               cast( case when upper( bed.Bedtype ) = 'ICU LEVEL 3 BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icuLv3,

               cast( case when upper( bed.Bedtype ) = 'ICU BURN UNIT BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as iciburn,

               cast( case when upper( bed.Bedtype ) = 'ICU LEVEL 2 BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as icuLv2,

               cast( case when upper( bed.Bedtype ) = 'NEONATAL ICU'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as neonatal,

               cast( case when upper( bed.Bedtype ) = 'SUITE ROOM BED TYPE'
*                        or upper( bed.Bedtype ) = 'SUITE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as suiteroom,

               cast( case when upper(bed.Bedtype) = 'WARD ISOLATION BED TYPE'
                       then  bed.noofdays
                     else null
               end as decimal( 4 ) ) as wardiso

      from zipd_fbill_hdr as fbill
*      inner join zipd_bed_item as bed
      inner join zfbill_iv_bedtype as bed
      on fbill.adm_id = bed.adm_id
      and sl_no <> 3301 ;


      return select
        client,
        patientid,
        admno,
        fbillno,
        fbilldt,
        patientname,
        payer,
        payerCat,
        status,
        sum( icu )          as icu,
        sum( daycare    )   as daycare   ,
        sum( icubcharge )   as icubcharge,
        sum( icuisorm   )   as icuisorm  ,
        sum( isoicurm   )   as isoicurm  ,
        sum( rgeneral )     as rgeneral,
        sum( rexec )        as rexec,
        sum( rdouble )      as rdouble,
        sum( singel )       as singel,
        sum( pvtisorm )     as pvtisorm,
        sum( isoward )      as isoward,
        sum( icuward )      as icuward ,
        sum( hduward     )  as hduward,
        sum( generalward )  as generalward,
        sum( angio1      )  as angio1,
        sum( privateroom )  as privateroom,
        sum( semipriroom )  as semipriroom,
        sum( gyne        )  as gyne,
        sum( pediaICU    )  as pediaICU,
        sum( paediaWard  )  as paediaWard,
        sum( icuLv1      )  as icuLv1,
        sum( icuLv3      )  as icuLv3,
        sum( iciburn     )  as iciburn,
        sum( icuLv2      )  as icuLv2,
        sum( neonatal    )  as neonatal,
        sum( suiteroom   )  as suiteroom,
        sum( wardiso )      as wardiso

from :lt_all_fbill_bed_days group by client, patientId, admno, patientname, fbillno, fbilldt, payer, payerCat, status;

  endmethod.
ENDCLASS.

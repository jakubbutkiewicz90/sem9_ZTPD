-- zad 1 A

insert into user_sdo_geom_metadata values
   ( 'FIGURY',
     'KSZTALT',
     mdsys.sdo_dim_array(
        mdsys.sdo_dim_element(
           'X',
           0,
           100,
           0.01
        ),
        mdsys.sdo_dim_element(
           'Y',
           0,
           100,
           0.01
        )
     ),
     null );

-- zad 1 B

select sdo_tune.estimate_rtree_index_size(
   3000000,
   8192,
   10,
   2,
   0
)
  from dual;

-- zad 1 C

create index figury_spatial_idx on
   figury (
      ksztalt
   )
      indextype is mdsys.spatial_index_v2;

-- zad 1 D

select id
  from figury
 where sdo_filter(
   ksztalt,
   mdsys.sdo_geometry(
      2001,
      null,
      mdsys.sdo_point_type(
         3,
         3,
         null
      ),
      null,
      null
   )
) = 'TRUE';

-- zad 1 E

select id
  from figury
 where sdo_relate(
   ksztalt,
   mdsys.sdo_geometry(
      2001,
      null,
      mdsys.sdo_point_type(
         3,
         3,
         null
      ),
      null,
      null
   ),
   'mask=ANYINTERACT'
) = 'TRUE';

-- zad 2 A

select mc.city_name as miasto,
       sdo_nn_distance(1) as odl
  from major_cities mc
 where sdo_nn(
      mc.geom,
      (
         select geom
           from major_cities
          where city_name = 'Warsaw'
      ),
      'sdo_num_res=10 unit=km',
      1
   ) = 'TRUE'
   and mc.city_name <> 'Warsaw';

-- zad 2 B

select mc.city_name as miasto
  from major_cities mc
 where sdo_within_distance(
      mc.geom,
      (
         select geom
           from major_cities
          where city_name = 'Warsaw'
      ),
      'distance=100 unit=km'
   ) = 'TRUE'
   and mc.city_name <> 'Warsaw';

-- zad 2 C

select cb.cntry_name as kraj,
       mc.city_name as miasto
  from country_boundaries cb,
       major_cities mc
 where cb.cntry_name = 'Slovakia'
   and sdo_relate(
   mc.geom,
   cb.geom,
   'mask=INSIDE'
) = 'TRUE';

-- zad 2 D

select cb.cntry_name as panstwo,
       sdo_geom.sdo_distance(
          cb.geom,
          pl.geom,
          1,
          'unit=km'
       ) as odl
  from country_boundaries cb,
       country_boundaries pl
 where pl.cntry_name = 'Poland'
   and sdo_relate(
   cb.geom,
   pl.geom,
   'mask=ANYINTERACT'
) <> 'TRUE';

-- zad 3 A

select cb.cntry_name,
       sdo_geom.sdo_length(
          sdo_geom.sdo_intersection(
             cb.geom,
             pl.geom,
             1
          ),
          1,
          'unit=km'
       ) as odleglosc
  from country_boundaries cb,
       country_boundaries pl
 where pl.cntry_name = 'Poland'
   and sdo_relate(
   cb.geom,
   pl.geom,
   'mask=TOUCH'
) = 'TRUE';

-- zad 3 B

select cntry_name
  from country_boundaries
 order by sdo_geom.sdo_area(
   geom,
   1,
   'unit=SQ_KM'
) desc
 fetch first 1 row only;

-- zad 3 C

select sdo_geom.sdo_area(
   sdo_geom.sdo_mbr(sdo_geom.sdo_union(
      w.geom,
      l.geom,
      1
   )),
   1,
   'unit=SQ_KM'
) as sq_km
  from major_cities w,
       major_cities l
 where w.city_name = 'Warsaw'
   and l.city_name = 'Lodz';

-- zad 3 D

select sdo_geom.sdo_union(
   pl.geom,
   pr.geom,
   1
).sdo_gtype as gtype
  from country_boundaries pl,
       major_cities pr
 where pl.cntry_name = 'Poland'
   and pr.city_name = 'Prague';

-- zad 3 E

select mc.city_name,
       cb.cntry_name
  from major_cities mc
  join country_boundaries cb
on mc.cntry_name = cb.cntry_name
 order by sdo_geom.sdo_distance(
   mc.geom,
   sdo_geom.sdo_centroid(
      cb.geom,
      1
   ),
   1
) asc
 fetch first 1 row only;

-- zad 3 F

select r.name,
       sum(sdo_geom.sdo_length(
          sdo_geom.sdo_intersection(
             r.geom,
             pl.geom,
             1
          ),
          1,
          'unit=km'
       )) as dlugosc
  from rivers r,
       country_boundaries pl
 where pl.cntry_name = 'Poland'
   and sdo_relate(
   r.geom,
   pl.geom,
   'mask=ANYINTERACT'
) = 'TRUE'
 group by r.name;
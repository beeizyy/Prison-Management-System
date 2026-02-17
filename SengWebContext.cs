using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using DataAccess;

namespace SengWeb.Data
{
    public class SengWebContext : DbContext
    {
        public SengWebContext(DbContextOptions<SengWebContext> options)
            : base(options)
        {
        }

        public DbSet<DataAccess.CELL> CELL { get; set; } = default!;
        public DbSet<DataAccess.DAVALAR> DAVALAR { get; set; } = default!;
        public DbSet<DataAccess.DISIPLIN_RECORDS> DISIPLIN_RECORDS { get; set; } = default!;
        public DbSet<DataAccess.EQUIPMENT> EQUIPMENT { get; set; } = default!;
        public DbSet<DataAccess.INMATE> INMATE { get; set; } = default!;
        public DbSet<DataAccess.STAFF> STAFF { get; set; } = default!;
        public DbSet<DataAccess.TRANSFER_RECORDS> TRANSFER_RECORDS { get; set; } = default!;
        public DbSet<DataAccess.VISIT> VISIT { get; set; } = default!;
        public DbSet<DataAccess.VISITOR> VISITOR { get; set; } = default!;

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            modelBuilder.Entity<DataAccess.INMATE>(entity =>
            {
                // ÖNEMLİ: İsim SQL'de oluşturduğumuz 'trg_InmateCapacity' ile karakteri karakterine aynı olmalıdır.
               // entity.ToTable(tb => tb.HasTrigger("trg_InmateCapacity"));
            });
        }
    }
}
using eCommerce.Model;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class ProductDiscountService :
            BaseCRUDService<ProductDiscountResponse, BaseSearchObject, ProductDiscountIB220188, ProductDiscountUpsertRequest, ProductDiscountUpsertRequest>, IProductDiscountService
    {
        private readonly eCommerceDbContext _context;

        public ProductDiscountService(eCommerceDbContext context, IMapper mapper) : base(context, mapper)
        {
            _context = context;
        }

        protected override IQueryable<ProductDiscountIB220188> ApplyFilter(IQueryable<ProductDiscountIB220188> query, BaseSearchObject search)
        {
            query = query.Include(a => a.Product);

            if (!string.IsNullOrEmpty(search.FTS))
            {
                query = query.Where(pt => pt.Product.Name.Contains(search.FTS));
            }
            return query;
        }

        public override async Task<PagedResult<ProductDiscountResponse>> GetAsync(BaseSearchObject search)
        {
            var query = _context.Set<ProductDiscountIB220188>().AsQueryable();
            query = ApplyFilter(query, search);

            int? totalCount = null;
            if (search.IncludeTotalCount)
            {
                totalCount = await query.CountAsync();
            }

            if (!search.RetrieveAll)
            {
                if (search.Page.HasValue)
                {
                    query = query.Skip(search.Page.Value * search.PageSize.Value);
                }
                if (search.PageSize.HasValue)
                {
                    query = query.Take(search.PageSize.Value);
                }
            }

            var list = await query.ToListAsync();
            var items = list.Select(MapToResponse).ToList();

            decimal sum = 0;
            foreach (var item in items)
            {
                sum += item.OldProductPrice - item.NewProductPrice;
            }

            return new PagedResult<ProductDiscountResponse>
            {
                Items = items,
                TotalCount = totalCount,
                TotalSavedMoney = sum
            };
        }

        protected override ProductDiscountResponse MapToResponse(ProductDiscountIB220188 entity)
        {
            entity = _context.ProductDiscounts.Include(p => p.Product).ThenInclude(pr => pr.Assets).Where(p => p.Id == entity.Id).FirstOrDefault();

            return new ProductDiscountResponse
            {
                Id = entity.Id,
                ProductId = entity.ProductId,
                ProductName = entity.Product.Name,
                Discount = entity.Discount,
                ValidFrom = entity.ValidFrom,
                ValidUntil = entity.ValidUntil,
                CreatedAt = entity.CreatedAt,
                OldProductPrice = entity.Product.Price,
                NewProductPrice = entity.Product.Price * (1 - entity.Discount),
                Assets = entity.Product.Assets.Select( a => new AssetResponse
                {
                    Id = a.Id,
                    Base64Content = a.Base64Content
                }).ToList()
            };
        }

        protected override Task BeforeInsert(ProductDiscountIB220188 entity, ProductDiscountUpsertRequest request)
        {
            if (request.ValidFrom >= request.ValidUntil)
            {
                throw new UserException("Valid From must be before Valid Until.");
            }

            var exists = _context.ProductDiscounts.Where(p => p.ProductId == request.ProductId 
                    && (
                        (request.ValidFrom >= p.ValidFrom && request.ValidFrom <= p.ValidUntil)
                        ||
                        (request.ValidUntil >= p.ValidFrom && request.ValidUntil <= p.ValidUntil)
                    )
                ).Any();
            if (exists) {
                throw new UserException("Product may only have one discount at the same time");
            }
 
            return base.BeforeInsert(entity, request);
        }
    }
}

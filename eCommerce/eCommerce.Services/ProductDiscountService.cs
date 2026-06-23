using Azure;
using eCommerce.Model.Exceptions;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using eCommerce.Services.Validators;
using FluentValidation;
using FluentValidation.Results;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class ProductDiscountService : BaseCRUDService<ProductDiscountIB220188, ProductDiscountResponse, ProductDiscountSearchObject, ProductDiscountUpsertRequest, ProductDiscountUpsertRequest>, IProductDiscountService
    {
        protected readonly IValidator<ProductDiscountUpsertRequest> _upsertValidator;

        public ProductDiscountService(ECommerceDbContext dbContext, MapsterMapper.IMapper mapper, IValidator<ProductDiscountUpsertRequest> upsertValidator) : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
            _upsertValidator = upsertValidator;
        }

        protected override async Task<IQueryable<ProductDiscountIB220188>> IncludeRelatedEntitiesAsync(
        ProductDiscountSearchObject? search,
        IQueryable<ProductDiscountIB220188> query = null!)
        {
            return await Task.FromResult(query.Include(x => x.Product).ThenInclude(x => x.Assets));
        }

        protected override IEnumerable<ProductDiscountIB220188> ApplyFilters(IEnumerable<ProductDiscountIB220188> query, ProductDiscountSearchObject? search)
        {
            if (search != null)
            {
                if (!string.IsNullOrWhiteSpace(search.FTS))
                {
                    query = query.Where(c => c.Product.Name.Contains(search.FTS, StringComparison.OrdinalIgnoreCase));
                }

                if (search.DiscountDate.HasValue)
                {
                    query = query.Where(c => c.ValidFrom <= search.DiscountDate.Value && c.ValidTo >= search.DiscountDate.Value);
                }
            }

            return query;
        }

        public override async Task<PageResult<ProductDiscountResponse>> GetAllAsync(ProductDiscountSearchObject? search = null)
        {
            IEnumerable<ProductDiscountIB220188> query = this._dbContext.Set<ProductDiscountIB220188>();

            query = await IncludeRelatedEntitiesAsync(search, query.AsQueryable());
            query = ApplyFilters(query, search);

            int? totalCount = null;

            if (search.IncludeTotalCount ?? false)
            {
                totalCount = query.Count();
            }

            if (!string.IsNullOrWhiteSpace(search.SortBy))
            {
                //TODO: parametrize sortBy to prevent SQL injection
                //query = query.AsQueryable().OrderBy(search.SortBy);
            }

            if (search.Page.HasValue)
            {
                query = query.Skip((search.Page.Value - 1) * search.PageSize.Value);
            }

            if (search.PageSize.HasValue)
            {
                query = query.Take(search.PageSize.Value);
            }

            var list = query.Select(entity => new ProductDiscountResponse
            {
                Id = entity.Id,
                Discount = entity.Discount,
                ValidFrom = entity.ValidFrom,
                ValidTo = entity.ValidTo,
                CreatedAt = entity.CreatedAt,
                OldPrice = entity.Product.Price,
                NewPrice = entity.Product.Price * (1 - entity.Discount),
                TotalSaved = entity.Product.Price * entity.Discount,
                ProductId = entity.ProductId,
                ProductName = entity.Product.Name,
                Assets = entity.Product.Assets.Select(x => new AssetResponse
                {
                    Id = x.Id,
                    Base64Content = x.Base64Content
                }).ToList()
            }).ToList();

            var pageResult = new PageResult<ProductDiscountResponse>
            {
                Items = list,
                TotalCount = totalCount
            };

            return await Task.FromResult(pageResult);
        }

        public override async Task<ProductDiscountResponse> GetByIdAsync(int id)
        {
            var entity = await _dbContext.ProductDiscounts.Include(x => x.Product).ThenInclude(p => p.Assets)
                .Where(x => x.Id == id).FirstOrDefaultAsync();
            if (entity == null)
            {
                throw new KeyNotFoundException($"{typeof(ProductDiscountIB220188).Name} with id {id} not found.");
            }

            return new ProductDiscountResponse
            {
                Id = entity.Id,
                Discount = entity.Discount,
                ValidFrom = entity.ValidFrom,
                ValidTo = entity.ValidTo,
                CreatedAt = entity.CreatedAt,
                OldPrice = entity.Product.Price,
                NewPrice = entity.Product.Price * (1 - entity.Discount),
                TotalSaved = entity.Product.Price * entity.Discount,
                ProductId = entity.ProductId,
                ProductName = entity.Product.Name,
                Assets = entity.Product.Assets.Select(x => new AssetResponse
                {
                    Id = x.Id,
                    Base64Content = x.Base64Content
                }).ToList()
            };
        }

        public override async Task<ProductDiscountResponse> InsertAsync(ProductDiscountUpsertRequest request)
        {
            var validationResult = await _upsertValidator.ValidateAsync(request);
            if (validationResult.IsValid == false)
            {
                var errors = validationResult.Errors.Select(e => _mapper.Map<ValidationFailure>(e));
                throw new ValidationException(errors);
            }

            var existingDiscount = await _dbContext.ProductDiscounts.Where(x => x.ProductId == request.ProductId &&
                (
                    (request.ValidFrom >= x.ValidFrom && request.ValidFrom <= x.ValidTo) ||
                    (request.ValidTo >= x.ValidFrom && request.ValidTo <= x.ValidTo)
                )
            ).FirstOrDefaultAsync();

            if (existingDiscount != null)
            {
                throw new ClinetException("Product already has a discount for selected date and time range.");
            }

            var entity = MapInsertRequestToEntity(request);

            // Set the Id property
            var entityType = entity.GetType();
            var idProperty = entityType.GetProperty("Id");
            //idProperty?.SetValue(entity, GenerateNewId());

            // Set CreatedAt if exists
            var createdAtProperty = entityType.GetProperty("CreatedAt");
            if (createdAtProperty?.CanWrite == true)
            {
                createdAtProperty.SetValue(entity, DateTime.UtcNow);
            }

            _dbContext.Set<ProductDiscountIB220188>().Add(entity);
            await _dbContext.SaveChangesAsync();

            return await Task.FromResult(_mapper.Map<ProductDiscountResponse>(entity));
        }

        /// <summary>
        /// Updates an existing entity in the data source.
        /// </summary>
        public virtual async Task<ProductDiscountResponse> UpdateAsync(int id, ProductDiscountUpsertRequest request)
        {
            var validationResult = await _updateValidator.ValidateAsync(request);
            if (validationResult.IsValid == false)
            {
                var errors = validationResult.Errors.Select(e => _mapper.Map<ValidationFailure>(e));
                throw new FluentValidation.ValidationException(errors);
            }


            var entity = this._dbContext.Set<ProductDiscountIB220188>().Find(id);

            if (entity == null)
                throw new KeyNotFoundException($"{typeof(ProductDiscountIB220188).Name} with id {id} not found.");

            var existingDiscount = await _dbContext.ProductDiscounts.Where(x => x.ProductId == request.ProductId &&
                (
                    request.ValidFrom >= x.ValidFrom && request.ValidFrom <= x.ValidTo ||
                    request.ValidTo >= request.ValidFrom && request.ValidTo <= x.ValidTo
                )
            ).FirstOrDefaultAsync();

            if (existingDiscount != null)
            {
                throw new ClinetException("Product already has a discount for selected date and time range.");
            }

            MapUpdateRequestToEntity(request, entity);

            // Update the UpdatedAt timestamp
            var updatedAtProperty = entity.GetType().GetProperty("UpdatedAt");
            if (updatedAtProperty?.CanWrite == true)
            {
                updatedAtProperty.SetValue(entity, DateTime.UtcNow);
            }

            await this._dbContext.SaveChangesAsync();

            return await Task.FromResult(_mapper.Map<ProductDiscountResponse>(entity));
        }
    }
}

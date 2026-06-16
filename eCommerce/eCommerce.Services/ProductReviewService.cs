using eCommerce.Model;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class ProductReviewService :
            BaseCRUDService<ProductReviewResponse, BaseSearchObject, ProductReview, ProductReviewUpsertRequest, ProductReviewUpsertRequest>, IProductReviewService
    {
        private readonly eCommerceDbContext _context;
        private readonly ILogger<ProductReviewService> _logger;

        public ProductReviewService(eCommerceDbContext context, IMapper mapper, ILogger<ProductReviewService> logger) : base(context, mapper)
        {
            _context = context;
            _logger = logger;
        }

        protected override IQueryable<ProductReview> ApplyFilter(IQueryable<ProductReview> query, BaseSearchObject search)
        {
            if (!string.IsNullOrEmpty(search.FTS))
            {
                query = query.Where(pt => pt.Product.Name.Contains(search.FTS));
            }

            query = query.Include(p => p.User).Include(p => p.Product);
            return query;
        }

        public async Task<ProductReviewPagedResult> GetAsyncReviews(BaseSearchObject search)
        {
            var query = _context.Set<ProductReview>().AsQueryable();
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

            var sum = 0;
            foreach(var item in items)
            {
                sum += item.Rating;
            }

            return new ProductReviewPagedResult
            {
                Items = items,
                TotalCount = totalCount,
                AverageRating = (double)sum / list.Count()
            };
        }

        protected override async Task BeforeInsert(ProductReview entity, ProductReviewUpsertRequest request)
        {
            var exists = await _context.ProductReviews.AnyAsync(pr => pr.UserId == request.UserId
                && pr.ProductId == request.ProductId);

            if (exists)
                throw new UserException("Korisnik vec ima recenziju za ovaj proizvod!");
        }

        protected override async Task BeforeUpdate(ProductReview entity, ProductReviewUpsertRequest request)
        {
            var exists = await _context.ProductReviews.AnyAsync(pr => pr.UserId == request.UserId
                && pr.ProductId == request.ProductId);

            if (exists)
                throw new UserException("Korisnik vec ima recenziju za ovaj proizvod!");
        }

        private ProductReviewResponse MapToResponse(ProductReview review)
        {
            review = _context.ProductReviews.Include(pr => pr.User).Include(pr => pr.Product).ThenInclude(p => p.Assets).FirstOrDefault(pr => pr.Id == review.Id);

            return new ProductReviewResponse
            {
                Id = review.Id,
                UserId = review.User.Id,
                UserName = review.User.FirstName + " " + review.User.LastName,
                ProductId = review.ProductId,
                ProductName = review.Product.Name,
                IsApproved = review.IsApproved,
                CreatedAt = review.CreatedAt,
                Rating = review.Rating,
                Comment = review.Comment,
                ProductPrice = review.Product.Price,
                Assets = review.Product.Assets.Select(a => new AssetResponse
                {
                    Id = a.Id,
                    Base64Content = a.Base64Content,
                }).ToList()
            };
        }
    }
}

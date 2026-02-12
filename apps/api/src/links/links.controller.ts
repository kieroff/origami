import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  HttpCode,
  HttpStatus,
  BadRequestException,
} from '@nestjs/common';
import { LinksService } from './links.service';
import { Public } from '@origami/auth';
import {
  CreateLinkSchema,
  UpdateLinkSchema,
  ListLinksQuerySchema,
} from './dto/link.schema';

@Controller('links')
export class LinksController {
  constructor(private readonly linksService: LinksService) {}

  @Public()
  @Post()
  async create(@Body() body: unknown) {
    const result = CreateLinkSchema.safeParse(body);
    if (!result.success) {
      throw new BadRequestException(result.error.flatten().fieldErrors);
    }
    return this.linksService.create(result.data);
  }

  @Public()
  @Get()
  async list(@Query() query: unknown) {
    const result = ListLinksQuerySchema.safeParse(query);
    if (!result.success) {
      throw new BadRequestException(result.error.flatten().fieldErrors);
    }
    return this.linksService.list(result.data);
  }

  @Public()
  @Get(':id')
  async findById(@Param('id') id: string) {
    return this.linksService.findById(id);
  }

  @Public()
  @Patch(':id')
  async update(@Param('id') id: string, @Body() body: unknown) {
    const result = UpdateLinkSchema.safeParse(body);
    if (!result.success) {
      throw new BadRequestException(result.error.flatten().fieldErrors);
    }
    return this.linksService.update(id, result.data);
  }

  @Public()
  @Delete(':id')
  @HttpCode(HttpStatus.OK)
  async deactivate(@Param('id') id: string) {
    return this.linksService.deactivate(id);
  }
}
